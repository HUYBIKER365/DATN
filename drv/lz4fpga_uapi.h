/* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note */
#ifndef LZ4FPGA_UAPI_H
#define LZ4FPGA_UAPI_H
#include <linux/types.h>
#include <linux/ioctl.h>

#define LZ4FPGA_ABI_VERSION 1
#define LZ4FPGA_MAX_INPUT 4096U
#define LZ4FPGA_MAX_OUTPUT 4128U
#define LZ4FPGA_ID 0x4c5a3402U /* 32-bit datapath core */

/* Fixed layout for aarch64 and 32-bit compat. All reserved fields MUST be 0. */
struct lz4fpga_info {
	__u32 abi_version, hw_id, max_input, max_output;
	__u32 clock_hz, features, reserved[2];
};
struct lz4fpga_job {
	__aligned_u64 src;
	__aligned_u64 dst;
	__u32 src_len, dst_capacity, dst_len, cycles;
	__u32 timeout_ms, flags, hw_status, hw_error;
};
#define LZ4FPGA_IOC_INFO _IOR('L', 0, struct lz4fpga_info)
#define LZ4FPGA_IOC_COMPRESS _IOWR('L', 1, struct lz4fpga_job)
#define LZ4FPGA_IOC_RESET _IO('L', 2)
#define LZ4FPGA_FEATURE_DMA 1U
#endif
