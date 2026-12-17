// (C) 2001-2026 Altera Corporation. All rights reserved.
// Your use of Altera Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License Subscription 
// Agreement, Altera IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the applicable 
// agreement for further details.


// synthesis translate_off
`timescale 1ns / 1ps
// synthesis translate_on

// turn off superfluous verilog processor warnings 
// altera message_level Level1 
// altera message_off 10034 10035 10036 10037 10230 10240 10030 

module altera_avalon_sysid_qsys #(
    parameter USE_MANUAL_ID = 1,
    parameter MANUAL_ID = 1,
    parameter HASH_ID = 1,
    parameter TIMESTAMP = 1
)(
    // inputs:
     address,
     clock,
     reset_n,
    
    // outputs:
     readdata
)
;

  output  [ 31: 0] readdata;
  input            address;
  input            clock;
  input            reset_n;

  wire    [ 31: 0] readdata /* synthesis keep */;
  
  //control_slave, which is an e_avalon_slave
  assign readdata = address ? TIMESTAMP : ( USE_MANUAL_ID ? MANUAL_ID : HASH_ID );

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "AKY/VDqroC56S5zYqI2FH+pDtMm2XXjvzWe8rGJiybS03yo4KNBMg81pmtWbHVIPiTA81zIuGQJqb5vOIzimr/z+D85S4Jjtk9u3+kDOlkJUsrbYjDeARoR1d2Gy20nZHckh8FGW+dSF0ir+jochMyts2Y//A4WlmCaB7gD83g5rkI4jT1ldDhtPnUUhGKawcEehCEezQ12Toa+YG3kf1PWegnVnp6lxL1nZ0P1Qzo8OaYX9r6pTXKd6LWl4NTF8KyJetXwl5BcT/9yZ/GAYZ+iltDi6OtHFgZUjZoHBApXdj98DP3vVK/fxiSxd2ZUSDN/0HCGxvmw5nOCmkb15YlLIr+3asyqceIJArHlIv3+CKOYPbPRfbdy7EgYTiVDAtGw8K7axgXn+mHwSG1r+aANXs2+sphf1SnUVzWUBa3yjkaNgHibpTTdisG7Ic8+t6+kbjL511a6pRYQiuJhXw6zEqfe9s9TTDjp0TYLd9JSoaebylUbTAQJCk42Txci93AJzKj3FzjWwvKAUjagahFlFpPvOvoctXq7eQGAjeaICd6KshCEIjOKmUlWqpiNJgIlJZocs1xp2fObMDcu3gWXzgOAZuFeXmpXwTydWzu6l6DoiAcyBK3m3LLS1NL0SNTmPxSH0Ih2PkCl3RmvRzKBQ/v9ByMrkDyN8umOiSEJiwX2MkQcG9mq25CBaSRY3NWd/axw/5whHFO+sjMkNHJSipL6LIccOIt2lu0Qne/RNNwXZs3lwqGWgnX6+PRy4VQFxsZhhDfbh09JZ9lJnDj4Ap6Cy0C2nnorDJEPrdkWv3KBsYFoxKRKLAzJUahiAt/uoIKSgrUBBjl+ZHJ+urC4/4yuwdxZYMjrqVEMJKMAvoPebymBruUmurJ685GggnhcCbXwEBP1SgGW5dGinYwQMB/d+Yy0X3S95FNdpd1m79CBAN1L8UwFojQVThLNVO/CbOjayhI7AP4eG8WGi9YwsaOUr69bvOxiLckPtzDZFFlXkgM9CZxbFckhX9FHy"
`endif