// SPDX-License-Identifier: GPL-2.0-or-later
/* LZ4 block compressor client: Linux 6.12, lz4_avalon ID 0x4c5a3402 (32-bit stream). */
#include <linux/completion.h>
#include <linux/compat.h>
#include <linux/dma-mapping.h>
#include <linux/dmaengine.h>
#include <linux/fs.h>
#include <linux/io.h>
#include <linux/iopoll.h>
#include <linux/jiffies.h>
#include <linux/kref.h>
#include <linux/miscdevice.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/of.h>
#include <linux/platform_device.h>
#include <linux/slab.h>
#include <linux/uaccess.h>
#include "lz4fpga_uapi.h"

#define R_CONTROL 0x00
#define R_STATUS 0x04
#define R_INPUT 0x08
#define R_OUTPUT 0x0c
#define R_ID 0x18
#define R_MAX 0x1c
#define R_CYCLES 0x20
#define R_ERROR 0x24
#define START BIT(0)
#define ABORT BIT(1)
#define CLEAR BIT(2)
#define BUSY BIT(0)
#define DONE BIT(1)
#define ERROR BIT(2)
#define RX_ALLOCATION 8192
#define STREAM_BYTES 4U /* Avalon-ST width: 32 bit */

struct lz4_completion {
	struct completion done;
	enum dmaengine_tx_result result;
};
struct lz4_device {
	struct device *dev, *tx_dev, *rx_dev;
	void __iomem *regs;
	struct dma_chan *tx, *rx;
	void *input, *output;
	dma_addr_t input_dma, output_dma;
	struct lz4_completion tx_done, rx_done;
	struct miscdevice misc;
	struct mutex lock;
	struct kref ref;
	u32 clock_hz;
	bool opened, removed, poisoned, quarantine;
};

static void lz4_free(struct kref *ref)
{
	struct lz4_device *d = container_of(ref, struct lz4_device, ref);
	put_device(d->dev);
	kfree(d);
}

static void lz4_callback(void *arg, const struct dmaengine_result *result)
{
	struct lz4_completion *c = arg;
	c->result = result ? result->result : DMA_TRANS_ABORTED;
	complete(&c->done);
}

static int lz4_queue(struct dma_chan *chan, dma_addr_t address, u32 length,
		     enum dma_transfer_direction dir, struct lz4_completion *c)
{
	struct dma_async_tx_descriptor *desc;
	dma_cookie_t cookie;
	reinit_completion(&c->done);
	c->result = DMA_TRANS_ABORTED;
	desc = dmaengine_prep_slave_single(chan, address, length, dir,
					  DMA_PREP_INTERRUPT | DMA_CTRL_ACK);
	if (!desc)
		return -EIO;
	desc->callback_result = lz4_callback;
	desc->callback_param = c;
	cookie = dmaengine_submit(desc);
	return dma_submit_error(cookie);
}

static int lz4_wait(struct lz4_completion *c, unsigned long deadline)
{
	long ret;
	if (time_after_eq(jiffies, deadline))
		return -ETIMEDOUT;
	ret = wait_for_completion_interruptible_timeout(&c->done, deadline - jiffies);
	if (ret < 0)
		return ret;
	if (!ret)
		return -ETIMEDOUT;
	return c->result == DMA_TRANS_NOERROR ? 0 : -EIO;
}

/* Called with mutex held. Never return buffers to the allocator while DMA may
 * still own them. Failed hardware reset deliberately pins resources until reboot.
 */
static int lz4_stop(struct lz4_device *d)
{
	int txret, rxret;
	writel(ABORT, d->regs + R_CONTROL);
	readl(d->regs + R_STATUS);
	txret = dmaengine_terminate_sync(d->tx);
	rxret = dmaengine_terminate_sync(d->rx);
	/* terminate_sync skips synchronize on error: still drain any callback. */
	dmaengine_synchronize(d->tx);
	dmaengine_synchronize(d->rx);
	if (txret || rxret) {
		if (!d->quarantine) {
			d->quarantine = true;
			d->poisoned = true;
			__module_get(THIS_MODULE);
			dev_err(d->dev, "DMA reset failed: buffers/modules pinned; reboot required\n");
		}
		return -EIO;
	}
	return 0;
}

static int lz4_compress(struct lz4_device *d, struct lz4fpga_job *job)
{
	unsigned long deadline;
	u32 status, tx_len;
	int ret;
	if (job->flags || job->src_len > LZ4FPGA_MAX_INPUT ||
	    job->dst_capacity < LZ4FPGA_MAX_OUTPUT || !job->dst ||
	    (job->src_len && !job->src) || job->timeout_ms > 10000)
		return -EINVAL;
	if (d->poisoned)
		return -EIO;
	/* The 32-bit core consumes exactly ceil(src_len/4) words: pad TX with zeros.
	 * R_INPUT keeps the true byte count; padding bytes are ignored by the core.
	 */
	tx_len = ALIGN(job->src_len, STREAM_BYTES);
	if (copy_from_user(d->input, u64_to_user_ptr(job->src), job->src_len))
		return -EFAULT;
	memset((u8 *)d->input + job->src_len, 0, tx_len - job->src_len);
	job->dst_len = 0;
	job->cycles = 0;
	job->hw_status = readl(d->regs + R_STATUS);
	job->hw_error = readl(d->regs + R_ERROR);
	if (job->hw_status & BUSY)
		return -EBUSY;
	/* Receiver owns exactly MAX_OUTPUT bytes; extra allocation is guard room. */
	memset(d->output, 0, RX_ALLOCATION);
	dma_wmb();
	writel(CLEAR, d->regs + R_CONTROL);
	writel(job->src_len, d->regs + R_INPUT);
	ret = lz4_queue(d->rx, d->output_dma, LZ4FPGA_MAX_OUTPUT,
			DMA_DEV_TO_MEM, &d->rx_done);
	if (ret)
		goto failed;
	/* Arm RX first, before START or TX can produce compressed bytes. */
	dma_async_issue_pending(d->rx);
	if (job->src_len) {
		ret = lz4_queue(d->tx, d->input_dma, tx_len,
				DMA_MEM_TO_DEV, &d->tx_done);
		if (ret)
			goto failed;
	}
	deadline = jiffies + msecs_to_jiffies(job->timeout_ms ?: 2000);
	writel(START, d->regs + R_CONTROL); /* bit8=0: external Avalon-ST */
	readl(d->regs + R_STATUS);
	if (job->src_len)
		dma_async_issue_pending(d->tx);
	ret = lz4_wait(&d->rx_done, deadline);
	if (ret)
		goto failed;
	if (job->src_len) {
		ret = lz4_wait(&d->tx_done, deadline);
		if (ret)
			goto failed;
	}
	dmaengine_synchronize(d->rx);
	dmaengine_synchronize(d->tx);
	/* CSR sticky DONE can trail the last streaming handshake by a few clocks. */
	ret = readl_poll_timeout(d->regs + R_STATUS, status,
				status & (DONE | ERROR), 1, 1000);
	if (ret)
		goto failed;
	job->hw_status = status;
	job->hw_error = readl(d->regs + R_ERROR);
	job->dst_len = readl(d->regs + R_OUTPUT);
	job->cycles = readl(d->regs + R_CYCLES);
	if ((status & (ERROR | BUSY)) || !job->dst_len ||
	    job->dst_len > LZ4FPGA_MAX_OUTPUT ||
	    job->dst_len > job->src_len + job->src_len / 255 + 16) {
		ret = -EIO;
		goto failed;
	}
	dma_rmb();
	if (copy_to_user(u64_to_user_ptr(job->dst), d->output, job->dst_len))
		return -EFAULT;
	return 0;
failed:
	job->hw_status = readl(d->regs + R_STATUS);
	job->hw_error = readl(d->regs + R_ERROR);
	job->dst_len = 0;
	/* Any interrupted stream can leave data in Platform Designer adapters.
 * Fail closed; do not pretend a CSR reset flushes every external ST FIFO.
 */
	d->poisoned = true;
	dev_err(d->dev, "job failed %d, status=%#x error=%u; reinitialize FPGA before reuse\n",
		ret, job->hw_status, job->hw_error);
	lz4_stop(d);
	return ret;
}

static long lz4_ioctl(struct file *file, unsigned int cmd, unsigned long arg)
{
	struct lz4_device *d = file->private_data;
	struct lz4fpga_job job;
	struct lz4fpga_info info = { 0 };
	void __user *user = (void __user *)arg;
	long ret;
	if (mutex_lock_interruptible(&d->lock))
		return -ERESTARTSYS;
	if (d->removed) {
		ret = -ENODEV;
		goto out;
	}
	switch (cmd) {
	case LZ4FPGA_IOC_INFO:
		info.abi_version = LZ4FPGA_ABI_VERSION;
		info.hw_id = readl(d->regs + R_ID);
		info.max_input = LZ4FPGA_MAX_INPUT;
		info.max_output = LZ4FPGA_MAX_OUTPUT;
		info.clock_hz = d->clock_hz;
		info.features = LZ4FPGA_FEATURE_DMA;
		ret = copy_to_user(user, &info, sizeof(info)) ? -EFAULT : 0;
		break;
	case LZ4FPGA_IOC_COMPRESS:
		if (copy_from_user(&job, user, sizeof(job))) {
			ret = -EFAULT;
			break;
		}
		ret = lz4_compress(d, &job);
		if (copy_to_user(user, &job, sizeof(job)))
			ret = -EFAULT;
		break;
	case LZ4FPGA_IOC_RESET:
		/* Only an idle, non-poisoned pipeline can be reset in software. */
		ret = d->poisoned ? -EIO : lz4_stop(d);
		break;
	default:
		ret = -ENOTTY;
	}
out:
	mutex_unlock(&d->lock);
	return ret;
}

static int lz4_open(struct inode *inode, struct file *file)
{
	struct lz4_device *d = container_of(file->private_data, struct lz4_device, misc);
	int ret = 0;
	mutex_lock(&d->lock);
	if (d->removed)
		ret = -ENODEV;
	else if (d->opened)
		ret = -EBUSY;
	else {
		d->opened = true;
		kref_get(&d->ref);
		file->private_data = d;
		nonseekable_open(inode, file);
	}
	mutex_unlock(&d->lock);
	return ret;
}

static int lz4_release(struct inode *inode, struct file *file)
{
	struct lz4_device *d = file->private_data;
	mutex_lock(&d->lock);
	d->opened = false;
	mutex_unlock(&d->lock);
	kref_put(&d->ref, lz4_free);
	return 0;
}

static const struct file_operations lz4_fops = {
	.owner = THIS_MODULE, .open = lz4_open, .release = lz4_release,
	.unlocked_ioctl = lz4_ioctl,
#ifdef CONFIG_COMPAT
	.compat_ioctl = compat_ptr_ioctl,
#endif
};

static void lz4_release_dma(struct lz4_device *d)
{
	if (d->quarantine)
		return;
	if (d->input)
		dma_free_coherent(d->tx_dev, LZ4FPGA_MAX_INPUT, d->input, d->input_dma);
	if (d->output)
		dma_free_coherent(d->rx_dev, RX_ALLOCATION, d->output, d->output_dma);
	if (d->rx)
		dma_release_channel(d->rx);
	if (d->tx)
		dma_release_channel(d->tx);
}

static int lz4_probe(struct platform_device *pdev)
{
	struct lz4_device *d;
	struct dma_slave_config cfg = { 0 };
	struct resource *res;
	int ret;
	d = kzalloc(sizeof(*d), GFP_KERNEL);
	if (!d)
		return -ENOMEM;
	d->dev = get_device(&pdev->dev);
	kref_init(&d->ref);
	mutex_init(&d->lock);
	init_completion(&d->tx_done.done);
	init_completion(&d->rx_done.done);
	res = platform_get_resource(pdev, IORESOURCE_MEM, 0);
	if (!res || resource_size(res) < 0x28) {
		ret = -EINVAL;
		goto fail;
	}
	d->regs = devm_ioremap_resource(&pdev->dev, res);
	if (IS_ERR(d->regs)) {
		ret = PTR_ERR(d->regs);
		goto fail;
	}
	if (readl(d->regs + R_ID) != LZ4FPGA_ID ||
	    readl(d->regs + R_MAX) != LZ4FPGA_MAX_INPUT) {
		ret = dev_err_probe(&pdev->dev, -ENODEV, "wrong LZ4 ID/MAX_BLOCK; check FPGA and CSR address\n");
		goto fail;
	}
	d->tx = dma_request_chan(&pdev->dev, "tx");
	if (IS_ERR(d->tx)) {
		ret = PTR_ERR(d->tx);
		d->tx = NULL;
		goto fail;
	}
	d->rx = dma_request_chan(&pdev->dev, "rx");
	if (IS_ERR(d->rx)) {
		ret = PTR_ERR(d->rx);
		d->rx = NULL;
		goto fail;
	}
	d->tx_dev = dmaengine_get_dma_device(d->tx);
	d->rx_dev = dmaengine_get_dma_device(d->rx);
	/* EOP and synchronous termination are requirements, not optional hints. */
	if (d->tx == d->rx ||
	    !of_device_is_compatible(d->tx_dev->of_node, "ptit,lz4-msgdma-1.0") ||
	    !of_device_is_compatible(d->rx_dev->of_node, "ptit,lz4-msgdma-1.0")) {
		ret = dev_err_probe(&pdev->dev, -EINVAL, "requires bundled lz4_msgdma provider for tx/rx\n");
		goto fail;
	}
	cfg.direction = DMA_MEM_TO_DEV;
	cfg.dst_addr_width = DMA_SLAVE_BUSWIDTH_4_BYTES;
	cfg.dst_maxburst = 1;
	ret = dmaengine_slave_config(d->tx, &cfg);
	if (ret)
		goto fail;
	memset(&cfg, 0, sizeof(cfg));
	cfg.direction = DMA_DEV_TO_MEM;
	cfg.src_addr_width = DMA_SLAVE_BUSWIDTH_4_BYTES;
	cfg.src_maxburst = 1;
	ret = dmaengine_slave_config(d->rx, &cfg);
	if (ret)
		goto fail;
	d->input = dma_alloc_coherent(d->tx_dev, LZ4FPGA_MAX_INPUT,
				      &d->input_dma, GFP_KERNEL);
	d->output = dma_alloc_coherent(d->rx_dev, RX_ALLOCATION,
				       &d->output_dma, GFP_KERNEL);
	if (!d->input || !d->output) {
		ret = -ENOMEM;
		goto fail;
	}
	if (upper_32_bits(d->input_dma) || upper_32_bits(d->output_dma)) {
		ret = -ERANGE;
		goto fail;
	}
	of_property_read_u32(pdev->dev.of_node, "clock-frequency", &d->clock_hz);
	ret = lz4_stop(d);
	if (ret)
		goto fail;
	d->misc.minor = MISC_DYNAMIC_MINOR;
	d->misc.name = "lz4fpga0";
	d->misc.fops = &lz4_fops;
	d->misc.parent = &pdev->dev;
	d->misc.mode = 0600;
	ret = misc_register(&d->misc);
	if (ret)
		goto fail;
	platform_set_drvdata(pdev, d);
	dev_info(&pdev->dev, "/dev/lz4fpga0 ready: 4096-byte blocks, DMA TX/RX, ABI 1\n");
	return 0;
fail:
	lz4_release_dma(d);
	if (!d->quarantine)
		kref_put(&d->ref, lz4_free);
	return dev_err_probe(&pdev->dev, ret, "LZ4 probe failed\n");
}

static void lz4_remove(struct platform_device *pdev)
{
	struct lz4_device *d = platform_get_drvdata(pdev);
	misc_deregister(&d->misc);
	mutex_lock(&d->lock);
	d->removed = true;
	lz4_stop(d);
	lz4_release_dma(d);
	mutex_unlock(&d->lock);
	if (!d->quarantine)
		kref_put(&d->ref, lz4_free);
}

static const struct of_device_id lz4_matches[] = {
	{ .compatible = "ptit,lz4-fpga" }, {}
};
MODULE_DEVICE_TABLE(of, lz4_matches);
static struct platform_driver lz4_driver = {
	.probe = lz4_probe, .remove = lz4_remove,
	.driver = { .name = "lz4-fpga", .of_match_table = lz4_matches,
		    .suppress_bind_attrs = true },
};
module_platform_driver(lz4_driver);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("DE25-Nano LZ4 block compressor DMA client and misc device");
