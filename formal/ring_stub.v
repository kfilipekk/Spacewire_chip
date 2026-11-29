//the ring oscillator is a loop, which a proof cannot take. here its output
//is free, which is all it is to the rest of the chip
module ring (input wire rst_n, input wire en, output wire q);
    assign q = $anyseq;
endmodule
