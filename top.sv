module top;
import router_test_pkg::*; // include the config files
import uvm_pkg::*; 	// used for accessign pre-defined classes and utilities(functions)
bit clock;
always
#10 clock=~clock;

src_if s0_if(clock);// instantiating and passing clock to interface
dst_if d0_if(clock);// 1 src and 3 dst
dst_if d1_if(clock);
dst_if d2_if(clock);
 
// DUT INSTANTIATION can be done in 2ways , name based and order based
/*router_top DUV(.clk(clock),.resetn(s0_if.resetn),.read_enb_0(d0_if.read_enb),.read_enb_1(d1_if.read_enb),.read_enb_2(d2_if.read_enb),.data_in(s0_if.data_in),.pkt_valid(s0_if.pkt_valid),.data_out_0(d0_if.data_out),.data_out_1(d1_if.data_out),.data_out_2(d2_if.data_out),.vld_out_0(d0_if.valid_out),.vld_out_1(d1_if.valid_out),.vld_out_2(d2_if.valid_out),.error(s0_if.error),.busy(s0_if.busy));*/
router_top DUV(clock,s0_if.resetn,d0_if.read_enb,d1_if.read_enb,d2_if.read_enb,s0_if.data_in,s0_if.pkt_valid,d0_if.data_out,d1_if.data_out,d2_if.data_out,d0_if.valid_out,d1_if.valid_out,d2_if.valid_out,s0_if.error,s0_if.busy);

initial
begin

// set the interface , top doesn't have hierarcy hence null. we are setting the static interface to virtual interface by mentioning data_type as virtual interface,
uvm_config_db#(virtual src_if)::set(null,"*","s_vif_0",s0_if);
uvm_config_db#(virtual dst_if)::set(null,"*","d_vif_0",d0_if);
uvm_config_db#(virtual dst_if)::set(null,"*","d_vif_1",d1_if);
uvm_config_db#(virtual dst_if)::set(null,"*","d_vif_2",d2_if);

run_test(); // calling the run_phase of test.

end  

// assertions

property pkt_vld;
	@(posedge clock)
	$rose(s0_if.pkt_valid) |=> s0_if.busy;
endproperty

A1: assert property (pkt_vld);

property stable;
	@(posedge clock)
	s0_if.busy |=> $stable(s0_if.data_in);
endproperty

A2: assert property (stable);

property read1;
	@(posedge clock)
	$rose(d0_if.valid_out) |=> ##[0:29] d0_if.read_enb;
endproperty

A3: assert property (read1);       

property read2;
	@(posedge clock)
	$rose(d1_if.valid_out) |=> ##[0:29] d1_if.read_enb;
endproperty

A4: assert property (read2);

property read3;
	@(posedge clock)
	$rose(d2_if.valid_out) |=> ##[0:29] d2_if.read_enb;
endproperty

A5: assert property (read3);  

/*
property valid1;
	bit [1:0] addr;
	@(posedge clock)
	($rose(s0_if.pkt_valid), addr = s0_if.data_in[1:0]) ##3 (addr == 0) |-> d0_if.valid_out;
endproperty

A6: assert property (valid1);  

property valid2;
	bit [1:0] addr;
	@(posedge clock)
	($rose(s0_if.pkt_valid), addr = s0_if.data_in[1:0]) ##3 (addr == 1) |-> d1_if.valid_out;
endproperty                                              

A7: assert property (valid2);   

property valid3;
	bit [1:0] addr;
	@(posedge clock)
	($rose(s0_if.pkt_valid), addr = s0_if.data_in[1:0]) ##3 (addr == 2) |-> d2_if.valid_out;
endproperty

A8: assert property (valid3);    
*/

property valid;
	@(posedge clock)
	$rose(s0_if.pkt_valid) |-> ##3 d0_if.valid_out|d1_if.valid_out|d2_if.valid_out;
endproperty

A9: assert property (valid);

property readen1;
	bit [1:0] addr;
	@(posedge clock)
	d0_if.valid_out ##1 !d0_if.valid_out |=> $fell(d0_if.read_enb);
endproperty

A10: assert property (readen1);    

property readen2;
	bit [1:0] addr;
	@(posedge clock)
	d1_if.valid_out ##1 !d1_if.valid_out |=> $fell(d1_if.read_enb);
endproperty

A11: assert property (readen2);

property readen3;
	bit [1:0] addr;
	@(posedge clock)
	d2_if.valid_out ##1 !d2_if.valid_out |=> $fell(d2_if.read_enb);
endproperty

A12: assert property (readen3);

endmodule