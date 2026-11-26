module prog_mem_Brtl
  (input  clk,
   input  we,
   input  [7:0] waddr,
   input  [15:0] wdata,
   input  [3:0] pair,
   input  [23:0] raddr,
   output [63:0] rdata);
  wire [1:0] n1128;
  wire [4:0] n1133;
  wire n1141;
  wire n1142;
  wire n1143;
  wire [1:0] n1146;
  wire [4:0] n1151;
  wire n1158;
  wire n1159;
  wire n1160;
  wire [1:0] n1163;
  wire [4:0] n1168;
  wire n1175;
  wire n1176;
  wire n1177;
  wire [1:0] n1180;
  wire [4:0] n1185;
  wire n1192;
  wire n1193;
  wire n1194;
  wire [1:0] n1197;
  wire [4:0] n1202;
  wire [63:0] n1209;
  wire [6:0] n1217;
  reg [15:0] n1223; // mem_rd
  wire [6:0] n1224;
  reg [15:0] n1226; // mem_rd
  wire [6:0] n1227;
  reg [15:0] n1229; // mem_rd
  wire [6:0] n1230;
  reg [15:0] n1232; // mem_rd
  wire [6:0] n1233;
  assign rdata = n1209; //(module output)
  /*# prog_mem.vhdl:33:37 */
  assign n1128 = waddr[7:6]; // extract
  /*# prog_mem.vhdl:33:68 */
  assign n1133 = waddr[4:0]; // extract
  /*# prog_mem.vhdl:37:24 */
  assign n1141 = pair[0]; // extract
  /*# prog_mem.vhdl:37:46 */
  assign n1142 = raddr[23]; // extract
  /*# prog_mem.vhdl:37:34 */
  assign n1143 = n1142 & n1141;
  /*# prog_mem.vhdl:37:17 */
  assign n1146 = n1143 ? 2'b01 : 2'b00;
  /*# prog_mem.vhdl:40:55 */
  assign n1151 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:37:24 */
  assign n1158 = pair[1]; // extract
  /*# prog_mem.vhdl:37:46 */
  assign n1159 = raddr[17]; // extract
  /*# prog_mem.vhdl:37:34 */
  assign n1160 = n1159 & n1158;
  /*# prog_mem.vhdl:37:17 */
  assign n1163 = n1160 ? 2'b10 : 2'b01;
  /*# prog_mem.vhdl:40:55 */
  assign n1168 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:37:24 */
  assign n1175 = pair[2]; // extract
  /*# prog_mem.vhdl:37:46 */
  assign n1176 = raddr[11]; // extract
  /*# prog_mem.vhdl:37:34 */
  assign n1177 = n1176 & n1175;
  /*# prog_mem.vhdl:37:17 */
  assign n1180 = n1177 ? 2'b11 : 2'b10;
  /*# prog_mem.vhdl:40:55 */
  assign n1185 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:37:24 */
  assign n1192 = pair[3]; // extract
  /*# prog_mem.vhdl:37:46 */
  assign n1193 = raddr[5]; // extract
  /*# prog_mem.vhdl:37:34 */
  assign n1194 = n1193 & n1192;
  /*# prog_mem.vhdl:37:17 */
  assign n1197 = n1194 ? 2'b00 : 2'b11;
  /*# prog_mem.vhdl:40:55 */
  assign n1202 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:31:9 */
  assign n1209 = {n1232, n1229, n1226, n1223};
  /*# prog_mem.vhdl:40:33 */
  reg [15:0] mem[127:0] ; // memory
  always @(posedge clk)
    if (1'b1)
      n1223 <= mem[n1217];
  always @(posedge clk)
    if (1'b1)
      n1226 <= mem[n1224];
  always @(posedge clk)
    if (1'b1)
      n1229 <= mem[n1227];
  always @(posedge clk)
    if (1'b1)
      n1232 <= mem[n1230];
  always @(posedge clk)
    if (we)
      mem[n1233] <= wdata;
  /*# prog_mem.vhdl:40:35 */
  assign n1217 = {n1197, n1202};
  /*# prog_mem.vhdl:40:33 */
  /*# prog_mem.vhdl:40:35 */
  assign n1224 = {n1180, n1185};
  /*# prog_mem.vhdl:40:35 */
  /*# prog_mem.vhdl:40:35 */
  assign n1227 = {n1163, n1168};
  /*# prog_mem.vhdl:40:35 */
  /*# prog_mem.vhdl:40:35 */
  assign n1230 = {n1146, n1151};
  /*# prog_mem.vhdl:40:35 */
  /*# prog_mem.vhdl:33:51 */
  assign n1233 = {n1128, n1133};
  /*# prog_mem.vhdl:33:21 */
endmodule

module host_spi_Brtl
  (input  clk,
   input  rst_n,
   input  sck,
   input  mosi,
   input  cs_n,
   output miso,
   output [15:0] bus_addr,
   output [15:0] bus_wdat,
   output bus_we,
   output bus_re,
   input  [15:0] bus_rdat);
  wire [2:0] sck_s;
  wire [2:0] mosi_s;
  wire [2:0] cs_s;
  wire [5:0] bits;
  wire [15:0] sh_in;
  wire [15:0] sh_out;
  wire rd;
  wire [15:0] addr;
  wire [2:0] fetch;
  wire [15:0] word;
  wire we;
  wire re;
  wire n977;
  wire [1:0] n984;
  wire [2:0] n985;
  wire [1:0] n986;
  wire [2:0] n987;
  wire [1:0] n988;
  wire [2:0] n989;
  wire [1:0] n990;
  wire [2:0] n991;
  wire n992;
  wire [15:0] n995;
  wire [15:0] n996;
  wire n997;
  wire n998;
  wire n999;
  wire n1000;
  wire n1001;
  wire n1002;
  wire n1003;
  wire n1004;
  wire n1005;
  wire n1006;
  wire n1007;
  wire [14:0] n1008;
  wire n1009;
  wire [15:0] n1010;
  wire [5:0] n1012;
  wire [30:0] n1013;
  wire n1014;
  wire n1016;
  wire [7:0] n1017;
  wire n1019;
  wire [7:0] n1020;
  wire n1022;
  wire n1023;
  wire [15:0] n1024;
  wire [5:0] n1026;
  wire n1029;
  wire n1031;
  wire n1033;
  wire [4:0] n1034;
  reg [15:0] n1035;
  reg [5:0] n1037;
  reg n1038;
  wire [7:0] n1039;
  reg [7:0] n1040;
  wire [7:0] n1041;
  reg [7:0] n1042;
  reg n1044;
  reg n1046;
  wire [30:0] n1047;
  wire n1049;
  wire n1050;
  wire [15:0] n1052;
  wire [14:0] n1053;
  wire [15:0] n1055;
  wire [15:0] n1056;
  wire [15:0] n1057;
  wire n1060;
  wire [15:0] n1061;
  wire n1062;
  wire n1064;
  wire [15:0] n1065;
  wire [5:0] n1066;
  wire [15:0] n1067;
  wire [15:0] n1068;
  wire n1069;
  wire [15:0] n1070;
  wire [15:0] n1071;
  wire n1073;
  wire n1074;
  wire [15:0] n1076;
  wire [5:0] n1078;
  wire [15:0] n1079;
  wire [15:0] n1081;
  wire n1083;
  wire [15:0] n1084;
  wire n1086;
  wire n1089;
  reg [15:0] n1109;
  reg [2:0] n1110;
  reg [2:0] n1111;
  reg [2:0] n1112;
  reg [5:0] n1113;
  reg [15:0] n1114;
  reg [15:0] n1115;
  reg n1116;
  reg [15:0] n1117;
  reg [2:0] n1118;
  wire [15:0] n1119;
  reg [15:0] n1120;
  reg n1121;
  reg n1122;
  assign miso = n977; //(module output)
  assign bus_addr = addr; //(module output)
  assign bus_wdat = n1109; //(module output)
  assign bus_we = we; //(module output)
  assign bus_re = re; //(module output)
  /*# host_spi.vhdl:27:12 */
  assign sck_s = n1110; // (signal)
  /*# host_spi.vhdl:27:19 */
  assign mosi_s = n1111; // (signal)
  /*# host_spi.vhdl:27:27 */
  assign cs_s = n1112; // (signal)
  /*# host_spi.vhdl:28:12 */
  assign bits = n1113; // (signal)
  /*# host_spi.vhdl:29:12 */
  assign sh_in = n1114; // (signal)
  /*# host_spi.vhdl:30:12 */
  assign sh_out = n1115; // (signal)
  /*# host_spi.vhdl:31:12 */
  assign rd = n1116; // (signal)
  /*# host_spi.vhdl:32:12 */
  assign addr = n1117; // (signal)
  /*# host_spi.vhdl:33:12 */
  assign fetch = n1118; // (signal)
  /*# host_spi.vhdl:34:12 */
  assign word = n1120; // (signal)
  /*# host_spi.vhdl:35:12 */
  assign we = n1121; // (signal)
  /*# host_spi.vhdl:35:16 */
  assign re = n1122; // (signal)
  /*# host_spi.vhdl:40:23 */
  assign n977 = sh_out[15]; // extract
  /*# host_spi.vhdl:47:28 */
  assign n984 = sck_s[1:0]; // extract
  /*# host_spi.vhdl:47:41 */
  assign n985 = {n984, sck};
  /*# host_spi.vhdl:48:29 */
  assign n986 = mosi_s[1:0]; // extract
  /*# host_spi.vhdl:48:42 */
  assign n987 = {n986, mosi};
  /*# host_spi.vhdl:49:27 */
  assign n988 = cs_s[1:0]; // extract
  /*# host_spi.vhdl:49:40 */
  assign n989 = {n988, cs_n};
  /*# host_spi.vhdl:52:28 */
  assign n990 = fetch[1:0]; // extract
  /*# host_spi.vhdl:52:41 */
  assign n991 = {n990, re};
  /*# host_spi.vhdl:54:21 */
  assign n992 = fetch[1]; // extract
  /*# host_spi.vhdl:59:30 */
  assign n995 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:58:13 */
  assign n996 = we ? n995 : addr;
  /*# host_spi.vhdl:62:26 */
  assign n997 = sck_s[2]; // extract
  /*# host_spi.vhdl:62:30 */
  assign n998 = ~n997;
  /*# host_spi.vhdl:62:45 */
  assign n999 = sck_s[1]; // extract
  /*# host_spi.vhdl:62:36 */
  assign n1000 = n999 & n998;
  /*# host_spi.vhdl:63:26 */
  assign n1001 = sck_s[2]; // extract
  /*# host_spi.vhdl:63:45 */
  assign n1002 = sck_s[1]; // extract
  /*# host_spi.vhdl:63:49 */
  assign n1003 = ~n1002;
  /*# host_spi.vhdl:63:36 */
  assign n1004 = n1003 & n1001;
  /*# host_spi.vhdl:65:22 */
  assign n1005 = ~rst_n;
  /*# host_spi.vhdl:65:35 */
  assign n1006 = cs_s[1]; // extract
  /*# host_spi.vhdl:65:28 */
  assign n1007 = n1005 | n1006;
  /*# host_spi.vhdl:70:31 */
  assign n1008 = sh_in[14:0]; // extract
  /*# host_spi.vhdl:70:53 */
  assign n1009 = mosi_s[1]; // extract
  /*# host_spi.vhdl:70:45 */
  assign n1010 = {n1008, n1009};
  /*# host_spi.vhdl:72:31 */
  assign n1012 = bits + 6'b000001;
  /*# host_spi.vhdl:73:22 */
  assign n1013 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:75:34 */
  assign n1014 = n1010[7]; // extract
  /*# host_spi.vhdl:74:21 */
  assign n1016 = n1013 == 31'b0000000000000000000000000000111;
  /*# host_spi.vhdl:77:58 */
  assign n1017 = n1010[7:0]; // extract
  /*# host_spi.vhdl:76:21 */
  assign n1019 = n1013 == 31'b0000000000000000000000000001111;
  /*# host_spi.vhdl:79:57 */
  assign n1020 = n1010[7:0]; // extract
  /*# host_spi.vhdl:78:21 */
  assign n1022 = n1013 == 31'b0000000000000000000000000010111;
  /*# host_spi.vhdl:82:31 */
  assign n1023 = ~rd;
  /*# host_spi.vhdl:82:25 */
  assign n1024 = n1023 ? n1010 : n1109;
  /*# host_spi.vhdl:82:25 */
  assign n1026 = n1023 ? 6'b011000 : n1012;
  /*# host_spi.vhdl:82:25 */
  assign n1029 = n1023 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:81:21 */
  assign n1031 = n1013 == 31'b0000000000000000000000000100111;
  /*# host_spi.vhdl:87:21 */
  assign n1033 = n1013 == 31'b0000000000000000000000000101111;
  /*# host_spi.vhdl:73:17 */
  assign n1034 = {n1033, n1031, n1022, n1019, n1016};
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1035 = n1109;
      5'b01000: n1035 = n1024;
      5'b00100: n1035 = n1109;
      5'b00010: n1035 = n1109;
      5'b00001: n1035 = n1109;
      default: n1035 = n1109;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1037 = 6'b100000;
      5'b01000: n1037 = n1026;
      5'b00100: n1037 = n1012;
      5'b00010: n1037 = n1012;
      5'b00001: n1037 = n1012;
      default: n1037 = n1012;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1038 = rd;
      5'b01000: n1038 = rd;
      5'b00100: n1038 = rd;
      5'b00010: n1038 = rd;
      5'b00001: n1038 = n1014;
      default: n1038 = rd;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n1039 = n996[7:0]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1040 = n1039;
      5'b01000: n1040 = n1039;
      5'b00100: n1040 = n1020;
      5'b00010: n1040 = n1039;
      5'b00001: n1040 = n1039;
      default: n1040 = n1039;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n1041 = n996[15:8]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1042 = n1041;
      5'b01000: n1042 = n1041;
      5'b00100: n1042 = n1041;
      5'b00010: n1042 = n1017;
      5'b00001: n1042 = n1041;
      default: n1042 = n1041;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1044 = 1'b0;
      5'b01000: n1044 = n1029;
      5'b00100: n1044 = 1'b0;
      5'b00010: n1044 = 1'b0;
      5'b00001: n1044 = 1'b0;
      default: n1044 = 1'b0;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n1034)
      5'b10000: n1046 = 1'b0;
      5'b01000: n1046 = 1'b0;
      5'b00100: n1046 = rd;
      5'b00010: n1046 = 1'b0;
      5'b00001: n1046 = 1'b0;
      default: n1046 = 1'b0;
    endcase
  /*# host_spi.vhdl:93:38 */
  assign n1047 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:93:38 */
  assign n1049 = n1047 == 31'b0000000000000000000000000100000;
  /*# host_spi.vhdl:93:29 */
  assign n1050 = n1049 & rd;
  /*# host_spi.vhdl:96:36 */
  assign n1052 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:99:37 */
  assign n1053 = sh_out[14:0]; // extract
  /*# host_spi.vhdl:99:51 */
  assign n1055 = {n1053, 1'b0};
  /*# host_spi.vhdl:93:17 */
  assign n1056 = n1050 ? word : n1055;
  /*# host_spi.vhdl:92:13 */
  assign n1057 = n1062 ? n1052 : n996;
  /*# host_spi.vhdl:93:17 */
  assign n1060 = n1050 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:92:13 */
  assign n1061 = n1004 ? n1056 : sh_out;
  /*# host_spi.vhdl:92:13 */
  assign n1062 = n1050 & n1004;
  /*# host_spi.vhdl:92:13 */
  assign n1064 = n1004 ? n1060 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n1065 = n1000 ? n1035 : n1109;
  /*# host_spi.vhdl:69:13 */
  assign n1066 = n1000 ? n1037 : bits;
  /*# host_spi.vhdl:69:13 */
  assign n1067 = n1000 ? n1010 : sh_in;
  /*# host_spi.vhdl:69:13 */
  assign n1068 = n1000 ? sh_out : n1061;
  /*# host_spi.vhdl:69:13 */
  assign n1069 = n1000 ? n1038 : rd;
  /*# host_spi.vhdl:69:13 */
  assign n1070 = {n1042, n1040};
  /*# host_spi.vhdl:69:13 */
  assign n1071 = n1000 ? n1070 : n1057;
  /*# host_spi.vhdl:69:13 */
  assign n1073 = n1000 ? n1044 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n1074 = n1000 ? n1046 : n1064;
  /*# host_spi.vhdl:65:13 */
  assign n1076 = n1007 ? n1109 : n1065;
  /*# host_spi.vhdl:65:13 */
  assign n1078 = n1007 ? 6'b000000 : n1066;
  /*# host_spi.vhdl:65:13 */
  assign n1079 = n1007 ? sh_in : n1067;
  /*# host_spi.vhdl:65:13 */
  assign n1081 = n1007 ? 16'b0000000000000000 : n1068;
  /*# host_spi.vhdl:65:13 */
  assign n1083 = n1007 ? 1'b0 : n1069;
  /*# host_spi.vhdl:65:13 */
  assign n1084 = n1007 ? n996 : n1071;
  /*# host_spi.vhdl:65:13 */
  assign n1086 = n1007 ? 1'b0 : n1073;
  /*# host_spi.vhdl:65:13 */
  assign n1089 = n1007 ? 1'b0 : n1074;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1109 <= n1076;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1110 <= n985;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1111 <= n987;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1112 <= n989;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1113 <= n1078;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1114 <= n1079;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1115 <= n1081;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1116 <= n1083;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1117 <= n1084;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1118 <= n991;
  /*# host_spi.vhdl:46:9 */
  assign n1119 = n992 ? bus_rdat : word;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1120 <= n1119;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1121 <= n1086;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n1122 <= n1089;
endmodule

module tt_um_kfilipekk_pemu
  (input  [7:0] ui_in,
   output [7:0] uo_out,
   input  [7:0] uio_in,
   output [7:0] uio_out,
   output [7:0] uio_oe,
   input  ena,
   input  clk,
   input  rst_n);
  wire [15:0] addr;
  wire [15:0] wdat;
  wire [15:0] rdat;
  wire we;
  wire re;
  wire miso;
  wire prog_sel;
  wire from_prog;
  wire [1:0] bank;
  wire [23:0] praddr;
  wire [63:0] prdata;
  wire [15:0] reg_dat;
  wire [15:0] scratch;
  wire [191:0] snap;
  wire [15:0] code;
  wire [15:0] hits;
  wire armed;
  wire ev;
  wire [39:0] grp;
  wire n3;
  wire n4;
  wire n5;
  wire [7:0] n12;
  wire n14;
  wire n15;
  wire [5:0] n17;
  wire [5:0] n18;
  wire [5:0] n19;
  wire [5:0] n20;
  wire [23:0] n21;
  wire n22;
  wire [7:0] n23;
  localparam [3:0] n24 = 4'b0000;
  wire n26;
  wire n31;
  wire n33;
  wire n34;
  wire [15:0] n35;
  wire n37;
  wire n45;
  wire [4:0] n48;
  wire n50;
  wire [4:0] n52;
  wire [4:0] n53;
  wire n54;
  wire [4:0] n56;
  wire [4:0] n57;
  wire n58;
  wire [4:0] n60;
  wire [4:0] n61;
  wire n62;
  wire [4:0] n64;
  wire [4:0] n65;
  wire n66;
  wire [4:0] n68;
  wire [4:0] n69;
  wire n70;
  wire [4:0] n72;
  wire [4:0] n73;
  wire n74;
  wire [4:0] n76;
  wire [4:0] n77;
  wire n78;
  wire [4:0] n80;
  wire [4:0] n81;
  wire n82;
  wire [4:0] n84;
  wire [4:0] n85;
  wire n86;
  wire [4:0] n88;
  wire [4:0] n89;
  wire n90;
  wire [4:0] n92;
  wire [4:0] n93;
  wire n94;
  wire [4:0] n96;
  wire [4:0] n97;
  wire n98;
  wire [4:0] n100;
  wire [4:0] n101;
  wire n102;
  wire [4:0] n104;
  wire [4:0] n105;
  wire n106;
  wire [4:0] n108;
  wire [4:0] n109;
  wire n110;
  wire [4:0] n112;
  wire [4:0] n113;
  wire n114;
  wire [4:0] n116;
  wire [4:0] n117;
  wire n118;
  wire [4:0] n120;
  wire [4:0] n121;
  wire n122;
  wire [4:0] n124;
  wire [4:0] n125;
  wire n126;
  wire [4:0] n128;
  wire [4:0] n129;
  wire n130;
  wire [4:0] n132;
  wire [4:0] n133;
  wire n134;
  wire [4:0] n136;
  wire [4:0] n137;
  wire n138;
  wire [4:0] n140;
  wire [4:0] n141;
  wire n149;
  wire [4:0] n152;
  wire n154;
  wire [4:0] n156;
  wire [4:0] n157;
  wire n158;
  wire [4:0] n160;
  wire [4:0] n161;
  wire n162;
  wire [4:0] n164;
  wire [4:0] n165;
  wire n166;
  wire [4:0] n168;
  wire [4:0] n169;
  wire n170;
  wire [4:0] n172;
  wire [4:0] n173;
  wire n174;
  wire [4:0] n176;
  wire [4:0] n177;
  wire n178;
  wire [4:0] n180;
  wire [4:0] n181;
  wire n182;
  wire [4:0] n184;
  wire [4:0] n185;
  wire n186;
  wire [4:0] n188;
  wire [4:0] n189;
  wire n190;
  wire [4:0] n192;
  wire [4:0] n193;
  wire n194;
  wire [4:0] n196;
  wire [4:0] n197;
  wire n198;
  wire [4:0] n200;
  wire [4:0] n201;
  wire n202;
  wire [4:0] n204;
  wire [4:0] n205;
  wire n206;
  wire [4:0] n208;
  wire [4:0] n209;
  wire n210;
  wire [4:0] n212;
  wire [4:0] n213;
  wire n214;
  wire [4:0] n216;
  wire [4:0] n217;
  wire n218;
  wire [4:0] n220;
  wire [4:0] n221;
  wire n222;
  wire [4:0] n224;
  wire [4:0] n225;
  wire n226;
  wire [4:0] n228;
  wire [4:0] n229;
  wire n230;
  wire [4:0] n232;
  wire [4:0] n233;
  wire n234;
  wire [4:0] n236;
  wire [4:0] n237;
  wire n238;
  wire [4:0] n240;
  wire [4:0] n241;
  wire n242;
  wire [4:0] n244;
  wire [4:0] n245;
  wire n253;
  wire [4:0] n256;
  wire n258;
  wire [4:0] n260;
  wire [4:0] n261;
  wire n262;
  wire [4:0] n264;
  wire [4:0] n265;
  wire n266;
  wire [4:0] n268;
  wire [4:0] n269;
  wire n270;
  wire [4:0] n272;
  wire [4:0] n273;
  wire n274;
  wire [4:0] n276;
  wire [4:0] n277;
  wire n278;
  wire [4:0] n280;
  wire [4:0] n281;
  wire n282;
  wire [4:0] n284;
  wire [4:0] n285;
  wire n286;
  wire [4:0] n288;
  wire [4:0] n289;
  wire n290;
  wire [4:0] n292;
  wire [4:0] n293;
  wire n294;
  wire [4:0] n296;
  wire [4:0] n297;
  wire n298;
  wire [4:0] n300;
  wire [4:0] n301;
  wire n302;
  wire [4:0] n304;
  wire [4:0] n305;
  wire n306;
  wire [4:0] n308;
  wire [4:0] n309;
  wire n310;
  wire [4:0] n312;
  wire [4:0] n313;
  wire n314;
  wire [4:0] n316;
  wire [4:0] n317;
  wire n318;
  wire [4:0] n320;
  wire [4:0] n321;
  wire n322;
  wire [4:0] n324;
  wire [4:0] n325;
  wire n326;
  wire [4:0] n328;
  wire [4:0] n329;
  wire n330;
  wire [4:0] n332;
  wire [4:0] n333;
  wire n334;
  wire [4:0] n336;
  wire [4:0] n337;
  wire n338;
  wire [4:0] n340;
  wire [4:0] n341;
  wire n342;
  wire [4:0] n344;
  wire [4:0] n345;
  wire n346;
  wire [4:0] n348;
  wire [4:0] n349;
  wire n357;
  wire [4:0] n360;
  wire n362;
  wire [4:0] n364;
  wire [4:0] n365;
  wire n366;
  wire [4:0] n368;
  wire [4:0] n369;
  wire n370;
  wire [4:0] n372;
  wire [4:0] n373;
  wire n374;
  wire [4:0] n376;
  wire [4:0] n377;
  wire n378;
  wire [4:0] n380;
  wire [4:0] n381;
  wire n382;
  wire [4:0] n384;
  wire [4:0] n385;
  wire n386;
  wire [4:0] n388;
  wire [4:0] n389;
  wire n390;
  wire [4:0] n392;
  wire [4:0] n393;
  wire n394;
  wire [4:0] n396;
  wire [4:0] n397;
  wire n398;
  wire [4:0] n400;
  wire [4:0] n401;
  wire n402;
  wire [4:0] n404;
  wire [4:0] n405;
  wire n406;
  wire [4:0] n408;
  wire [4:0] n409;
  wire n410;
  wire [4:0] n412;
  wire [4:0] n413;
  wire n414;
  wire [4:0] n416;
  wire [4:0] n417;
  wire n418;
  wire [4:0] n420;
  wire [4:0] n421;
  wire n422;
  wire [4:0] n424;
  wire [4:0] n425;
  wire n426;
  wire [4:0] n428;
  wire [4:0] n429;
  wire n430;
  wire [4:0] n432;
  wire [4:0] n433;
  wire n434;
  wire [4:0] n436;
  wire [4:0] n437;
  wire n438;
  wire [4:0] n440;
  wire [4:0] n441;
  wire n442;
  wire [4:0] n444;
  wire [4:0] n445;
  wire n446;
  wire [4:0] n448;
  wire [4:0] n449;
  wire n450;
  wire [4:0] n452;
  wire [4:0] n453;
  wire n461;
  wire [4:0] n464;
  wire n466;
  wire [4:0] n468;
  wire [4:0] n469;
  wire n470;
  wire [4:0] n472;
  wire [4:0] n473;
  wire n474;
  wire [4:0] n476;
  wire [4:0] n477;
  wire n478;
  wire [4:0] n480;
  wire [4:0] n481;
  wire n482;
  wire [4:0] n484;
  wire [4:0] n485;
  wire n486;
  wire [4:0] n488;
  wire [4:0] n489;
  wire n490;
  wire [4:0] n492;
  wire [4:0] n493;
  wire n494;
  wire [4:0] n496;
  wire [4:0] n497;
  wire n498;
  wire [4:0] n500;
  wire [4:0] n501;
  wire n502;
  wire [4:0] n504;
  wire [4:0] n505;
  wire n506;
  wire [4:0] n508;
  wire [4:0] n509;
  wire n510;
  wire [4:0] n512;
  wire [4:0] n513;
  wire n514;
  wire [4:0] n516;
  wire [4:0] n517;
  wire n518;
  wire [4:0] n520;
  wire [4:0] n521;
  wire n522;
  wire [4:0] n524;
  wire [4:0] n525;
  wire n526;
  wire [4:0] n528;
  wire [4:0] n529;
  wire n530;
  wire [4:0] n532;
  wire [4:0] n533;
  wire n534;
  wire [4:0] n536;
  wire [4:0] n537;
  wire n538;
  wire [4:0] n540;
  wire [4:0] n541;
  wire n542;
  wire [4:0] n544;
  wire [4:0] n545;
  wire n546;
  wire [4:0] n548;
  wire [4:0] n549;
  wire n550;
  wire [4:0] n552;
  wire [4:0] n553;
  wire n554;
  wire [4:0] n556;
  wire [4:0] n557;
  wire n565;
  wire [4:0] n568;
  wire n570;
  wire [4:0] n572;
  wire [4:0] n573;
  wire n574;
  wire [4:0] n576;
  wire [4:0] n577;
  wire n578;
  wire [4:0] n580;
  wire [4:0] n581;
  wire n582;
  wire [4:0] n584;
  wire [4:0] n585;
  wire n586;
  wire [4:0] n588;
  wire [4:0] n589;
  wire n590;
  wire [4:0] n592;
  wire [4:0] n593;
  wire n594;
  wire [4:0] n596;
  wire [4:0] n597;
  wire n598;
  wire [4:0] n600;
  wire [4:0] n601;
  wire n602;
  wire [4:0] n604;
  wire [4:0] n605;
  wire n606;
  wire [4:0] n608;
  wire [4:0] n609;
  wire n610;
  wire [4:0] n612;
  wire [4:0] n613;
  wire n614;
  wire [4:0] n616;
  wire [4:0] n617;
  wire n618;
  wire [4:0] n620;
  wire [4:0] n621;
  wire n622;
  wire [4:0] n624;
  wire [4:0] n625;
  wire n626;
  wire [4:0] n628;
  wire [4:0] n629;
  wire n630;
  wire [4:0] n632;
  wire [4:0] n633;
  wire n634;
  wire [4:0] n636;
  wire [4:0] n637;
  wire n638;
  wire [4:0] n640;
  wire [4:0] n641;
  wire n642;
  wire [4:0] n644;
  wire [4:0] n645;
  wire n646;
  wire [4:0] n648;
  wire [4:0] n649;
  wire n650;
  wire [4:0] n652;
  wire [4:0] n653;
  wire n654;
  wire [4:0] n656;
  wire [4:0] n657;
  wire n658;
  wire [4:0] n660;
  wire [4:0] n661;
  wire n669;
  wire [4:0] n672;
  wire n674;
  wire [4:0] n676;
  wire [4:0] n677;
  wire n678;
  wire [4:0] n680;
  wire [4:0] n681;
  wire n682;
  wire [4:0] n684;
  wire [4:0] n685;
  wire n686;
  wire [4:0] n688;
  wire [4:0] n689;
  wire n690;
  wire [4:0] n692;
  wire [4:0] n693;
  wire n694;
  wire [4:0] n696;
  wire [4:0] n697;
  wire n698;
  wire [4:0] n700;
  wire [4:0] n701;
  wire n702;
  wire [4:0] n704;
  wire [4:0] n705;
  wire n706;
  wire [4:0] n708;
  wire [4:0] n709;
  wire n710;
  wire [4:0] n712;
  wire [4:0] n713;
  wire n714;
  wire [4:0] n716;
  wire [4:0] n717;
  wire n718;
  wire [4:0] n720;
  wire [4:0] n721;
  wire n722;
  wire [4:0] n724;
  wire [4:0] n725;
  wire n726;
  wire [4:0] n728;
  wire [4:0] n729;
  wire n730;
  wire [4:0] n732;
  wire [4:0] n733;
  wire n734;
  wire [4:0] n736;
  wire [4:0] n737;
  wire n738;
  wire [4:0] n740;
  wire [4:0] n741;
  wire n742;
  wire [4:0] n744;
  wire [4:0] n745;
  wire n746;
  wire [4:0] n748;
  wire [4:0] n749;
  wire n750;
  wire [4:0] n752;
  wire [4:0] n753;
  wire n754;
  wire [4:0] n756;
  wire [4:0] n757;
  wire n758;
  wire [4:0] n760;
  wire [4:0] n761;
  wire n762;
  wire [4:0] n764;
  wire [4:0] n765;
  wire n773;
  wire [4:0] n776;
  wire n778;
  wire [4:0] n780;
  wire [4:0] n781;
  wire n782;
  wire [4:0] n784;
  wire [4:0] n785;
  wire n786;
  wire [4:0] n788;
  wire [4:0] n789;
  wire n790;
  wire [4:0] n792;
  wire [4:0] n793;
  wire n794;
  wire [4:0] n796;
  wire [4:0] n797;
  wire n798;
  wire [4:0] n800;
  wire [4:0] n801;
  wire n802;
  wire [4:0] n804;
  wire [4:0] n805;
  wire n806;
  wire [4:0] n808;
  wire [4:0] n809;
  wire n810;
  wire [4:0] n812;
  wire [4:0] n813;
  wire n814;
  wire [4:0] n816;
  wire [4:0] n817;
  wire n818;
  wire [4:0] n820;
  wire [4:0] n821;
  wire n822;
  wire [4:0] n824;
  wire [4:0] n825;
  wire n826;
  wire [4:0] n828;
  wire [4:0] n829;
  wire n830;
  wire [4:0] n832;
  wire [4:0] n833;
  wire n834;
  wire [4:0] n836;
  wire [4:0] n837;
  wire n838;
  wire [4:0] n840;
  wire [4:0] n841;
  wire n842;
  wire [4:0] n844;
  wire [4:0] n845;
  wire n846;
  wire [4:0] n848;
  wire [4:0] n849;
  wire n850;
  wire [4:0] n852;
  wire [4:0] n853;
  wire n854;
  wire [4:0] n856;
  wire [4:0] n857;
  wire n858;
  wire [4:0] n860;
  wire [4:0] n861;
  wire n862;
  wire [4:0] n864;
  wire [4:0] n865;
  wire n866;
  wire [4:0] n868;
  wire [4:0] n869;
  wire n871;
  wire n874;
  wire [39:0] n875;
  wire [39:0] n876;
  wire n878;
  wire n880;
  wire [39:0] n882;
  wire [4:0] n883;
  wire [15:0] n884;
  wire [4:0] n885;
  wire [15:0] n886;
  wire [15:0] n887;
  wire [4:0] n888;
  wire [15:0] n889;
  wire [15:0] n890;
  wire [4:0] n891;
  wire [15:0] n892;
  wire [15:0] n893;
  wire [4:0] n894;
  wire [15:0] n895;
  wire [15:0] n896;
  wire [4:0] n897;
  wire [15:0] n898;
  wire [15:0] n899;
  wire [4:0] n900;
  wire [15:0] n901;
  wire [15:0] n902;
  wire [4:0] n903;
  wire [15:0] n904;
  wire [15:0] n905;
  wire [15:0] n907;
  wire [15:0] n908;
  wire [15:0] n909;
  wire [1:0] n910;
  wire [30:0] n912;
  wire n914;
  wire n916;
  wire n918;
  wire n920;
  wire [3:0] n921;
  reg [15:0] n924;
  wire n925;
  wire [1:0] n926;
  wire [15:0] n927;
  wire n929;
  wire [1:0] n930;
  wire [15:0] n931;
  wire [15:0] n933;
  wire [15:0] n935;
  wire [15:0] n937;
  wire n939;
  wire n941;
  wire [39:0] n942;
  wire [1:0] n954;
  wire [15:0] n957;
  wire [7:0] n959;
  localparam [7:0] n960 = 8'b00000000;
  localparam [7:0] n961 = 8'b00000000;
  reg n962;
  reg [1:0] n963;
  reg [15:0] n964;
  reg [15:0] n965;
  reg [15:0] n966;
  reg [15:0] n967;
  reg n968;
  reg n969;
  reg [39:0] n970;
  wire [15:0] n971;
  assign uo_out = n959; //(module output)
  assign uio_out = n960; //(module output)
  assign uio_oe = n961; //(module output)
  /*# pemu_top.vhdl:36:18 */
  assign rdat = n957; // (signal)
  /*# pemu_top.vhdl:39:12 */
  assign prog_sel = n15; // (signal)
  /*# pemu_top.vhdl:40:12 */
  assign from_prog = n962; // (signal)
  /*# pemu_top.vhdl:41:12 */
  assign bank = n963; // (signal)
  /*# pemu_top.vhdl:42:12 */
  assign praddr = n21; // (signal)
  /*# pemu_top.vhdl:44:12 */
  assign reg_dat = n964; // (signal)
  /*# pemu_top.vhdl:45:12 */
  assign scratch = n965; // (signal)
  /*# pemu_top.vhdl:47:12 */
  assign code = n966; // (signal)
  /*# pemu_top.vhdl:47:18 */
  assign hits = n967; // (signal)
  /*# pemu_top.vhdl:48:12 */
  assign armed = n968; // (signal)
  /*# pemu_top.vhdl:48:19 */
  assign ev = n969; // (signal)
  /*# pemu_top.vhdl:50:12 */
  assign grp = n970; // (signal)
  /*# pemu_top.vhdl:63:5 */
  host_spi_Brtl u_host (
    .clk(clk),
    .rst_n(rst_n),
    .sck(n3),
    .mosi(n4),
    .cs_n(n5),
    .bus_rdat(rdat),
    .miso(miso),
    .bus_addr(addr),
    .bus_wdat(wdat),
    .bus_we(we),
    .bus_re(re));
  /*# pemu_top.vhdl:66:25 */
  assign n3 = ui_in[0]; // extract
  /*# pemu_top.vhdl:66:43 */
  assign n4 = ui_in[1]; // extract
  /*# pemu_top.vhdl:66:61 */
  assign n5 = ui_in[2]; // extract
  /*# pemu_top.vhdl:71:30 */
  assign n12 = addr[15:8]; // extract
  /*# pemu_top.vhdl:71:44 */
  assign n14 = n12 == 8'b00000000;
  /*# pemu_top.vhdl:71:21 */
  assign n15 = n14 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:74:30 */
  assign n17 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n18 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n19 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:30 */
  assign n20 = addr[5:0]; // extract
  /*# pemu_top.vhdl:74:15 */
  assign n21 = {n17, n18, n19, n20};
  /*# pemu_top.vhdl:76:5 */
  prog_mem_Brtl u_prog (
    .clk(clk),
    .we(n22),
    .waddr(n23),
    .wdata(wdat),
    .pair(4'b0000),
    .raddr(praddr),
    .rdata(prdata));
  /*# pemu_top.vhdl:78:34 */
  assign n22 = we & prog_sel;
  /*# pemu_top.vhdl:78:61 */
  assign n23 = addr[7:0]; // extract
  /*# pemu_top.vhdl:82:5 */
  tdc_line #(
    .N(192))
    u_tdc (
    .clk(clk),
    .din(n26),
    .snap(snap));
  /*# pemu_top.vhdl:84:43 */
  assign n26 = ui_in[3]; // extract
  /*# pemu_top.vhdl:89:22 */
  assign n31 = ~rst_n;
  /*# pemu_top.vhdl:97:38 */
  assign n33 = addr == 16'b1000000000000001;
  /*# pemu_top.vhdl:97:29 */
  assign n34 = n33 & we;
  /*# pemu_top.vhdl:97:17 */
  assign n35 = n34 ? wdat : scratch;
  /*# pemu_top.vhdl:103:35 */
  assign n37 = snap == 192'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  /*# pemu_top.vhdl:56:17 */
  assign n45 = snap[23]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n48 = n45 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n50 = snap[22]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n52 = n48 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n53 = n50 ? n52 : n48;
  /*# pemu_top.vhdl:56:17 */
  assign n54 = snap[21]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n56 = n53 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n57 = n54 ? n56 : n53;
  /*# pemu_top.vhdl:56:17 */
  assign n58 = snap[20]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n60 = n57 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n61 = n58 ? n60 : n57;
  /*# pemu_top.vhdl:56:17 */
  assign n62 = snap[19]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n64 = n61 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n65 = n62 ? n64 : n61;
  /*# pemu_top.vhdl:56:17 */
  assign n66 = snap[18]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n68 = n65 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n69 = n66 ? n68 : n65;
  /*# pemu_top.vhdl:56:17 */
  assign n70 = snap[17]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n72 = n69 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n73 = n70 ? n72 : n69;
  /*# pemu_top.vhdl:56:17 */
  assign n74 = snap[16]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n76 = n73 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n77 = n74 ? n76 : n73;
  /*# pemu_top.vhdl:56:17 */
  assign n78 = snap[15]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n80 = n77 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n81 = n78 ? n80 : n77;
  /*# pemu_top.vhdl:56:17 */
  assign n82 = snap[14]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n84 = n81 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n85 = n82 ? n84 : n81;
  /*# pemu_top.vhdl:56:17 */
  assign n86 = snap[13]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n88 = n85 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n89 = n86 ? n88 : n85;
  /*# pemu_top.vhdl:56:17 */
  assign n90 = snap[12]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n92 = n89 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n93 = n90 ? n92 : n89;
  /*# pemu_top.vhdl:56:17 */
  assign n94 = snap[11]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n96 = n93 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n97 = n94 ? n96 : n93;
  /*# pemu_top.vhdl:56:17 */
  assign n98 = snap[10]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n100 = n97 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n101 = n98 ? n100 : n97;
  /*# pemu_top.vhdl:56:17 */
  assign n102 = snap[9]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n104 = n101 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n105 = n102 ? n104 : n101;
  /*# pemu_top.vhdl:56:17 */
  assign n106 = snap[8]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n108 = n105 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n109 = n106 ? n108 : n105;
  /*# pemu_top.vhdl:56:17 */
  assign n110 = snap[7]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n112 = n109 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n113 = n110 ? n112 : n109;
  /*# pemu_top.vhdl:56:17 */
  assign n114 = snap[6]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n116 = n113 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n117 = n114 ? n116 : n113;
  /*# pemu_top.vhdl:56:17 */
  assign n118 = snap[5]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n120 = n117 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n121 = n118 ? n120 : n117;
  /*# pemu_top.vhdl:56:17 */
  assign n122 = snap[4]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n124 = n121 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n125 = n122 ? n124 : n121;
  /*# pemu_top.vhdl:56:17 */
  assign n126 = snap[3]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n128 = n125 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n129 = n126 ? n128 : n125;
  /*# pemu_top.vhdl:56:17 */
  assign n130 = snap[2]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n132 = n129 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n133 = n130 ? n132 : n129;
  /*# pemu_top.vhdl:56:17 */
  assign n134 = snap[1]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n136 = n133 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n137 = n134 ? n136 : n133;
  /*# pemu_top.vhdl:56:17 */
  assign n138 = snap[0]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n140 = n137 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n141 = n138 ? n140 : n137;
  /*# pemu_top.vhdl:56:17 */
  assign n149 = snap[47]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n152 = n149 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n154 = snap[46]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n156 = n152 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n157 = n154 ? n156 : n152;
  /*# pemu_top.vhdl:56:17 */
  assign n158 = snap[45]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n160 = n157 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n161 = n158 ? n160 : n157;
  /*# pemu_top.vhdl:56:17 */
  assign n162 = snap[44]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n164 = n161 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n165 = n162 ? n164 : n161;
  /*# pemu_top.vhdl:56:17 */
  assign n166 = snap[43]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n168 = n165 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n169 = n166 ? n168 : n165;
  /*# pemu_top.vhdl:56:17 */
  assign n170 = snap[42]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n172 = n169 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n173 = n170 ? n172 : n169;
  /*# pemu_top.vhdl:56:17 */
  assign n174 = snap[41]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n176 = n173 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n177 = n174 ? n176 : n173;
  /*# pemu_top.vhdl:56:17 */
  assign n178 = snap[40]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n180 = n177 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n181 = n178 ? n180 : n177;
  /*# pemu_top.vhdl:56:17 */
  assign n182 = snap[39]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n184 = n181 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n185 = n182 ? n184 : n181;
  /*# pemu_top.vhdl:56:17 */
  assign n186 = snap[38]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n188 = n185 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n189 = n186 ? n188 : n185;
  /*# pemu_top.vhdl:56:17 */
  assign n190 = snap[37]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n192 = n189 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n193 = n190 ? n192 : n189;
  /*# pemu_top.vhdl:56:17 */
  assign n194 = snap[36]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n196 = n193 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n197 = n194 ? n196 : n193;
  /*# pemu_top.vhdl:56:17 */
  assign n198 = snap[35]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n200 = n197 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n201 = n198 ? n200 : n197;
  /*# pemu_top.vhdl:56:17 */
  assign n202 = snap[34]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n204 = n201 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n205 = n202 ? n204 : n201;
  /*# pemu_top.vhdl:56:17 */
  assign n206 = snap[33]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n208 = n205 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n209 = n206 ? n208 : n205;
  /*# pemu_top.vhdl:56:17 */
  assign n210 = snap[32]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n212 = n209 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n213 = n210 ? n212 : n209;
  /*# pemu_top.vhdl:56:17 */
  assign n214 = snap[31]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n216 = n213 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n217 = n214 ? n216 : n213;
  /*# pemu_top.vhdl:56:17 */
  assign n218 = snap[30]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n220 = n217 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n221 = n218 ? n220 : n217;
  /*# pemu_top.vhdl:56:17 */
  assign n222 = snap[29]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n224 = n221 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n225 = n222 ? n224 : n221;
  /*# pemu_top.vhdl:56:17 */
  assign n226 = snap[28]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n228 = n225 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n229 = n226 ? n228 : n225;
  /*# pemu_top.vhdl:56:17 */
  assign n230 = snap[27]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n232 = n229 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n233 = n230 ? n232 : n229;
  /*# pemu_top.vhdl:56:17 */
  assign n234 = snap[26]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n236 = n233 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n237 = n234 ? n236 : n233;
  /*# pemu_top.vhdl:56:17 */
  assign n238 = snap[25]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n240 = n237 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n241 = n238 ? n240 : n237;
  /*# pemu_top.vhdl:56:17 */
  assign n242 = snap[24]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n244 = n241 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n245 = n242 ? n244 : n241;
  /*# pemu_top.vhdl:56:17 */
  assign n253 = snap[71]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n256 = n253 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n258 = snap[70]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n260 = n256 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n261 = n258 ? n260 : n256;
  /*# pemu_top.vhdl:56:17 */
  assign n262 = snap[69]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n264 = n261 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n265 = n262 ? n264 : n261;
  /*# pemu_top.vhdl:56:17 */
  assign n266 = snap[68]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n268 = n265 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n269 = n266 ? n268 : n265;
  /*# pemu_top.vhdl:56:17 */
  assign n270 = snap[67]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n272 = n269 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n273 = n270 ? n272 : n269;
  /*# pemu_top.vhdl:56:17 */
  assign n274 = snap[66]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n276 = n273 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n277 = n274 ? n276 : n273;
  /*# pemu_top.vhdl:56:17 */
  assign n278 = snap[65]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n280 = n277 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n281 = n278 ? n280 : n277;
  /*# pemu_top.vhdl:56:17 */
  assign n282 = snap[64]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n284 = n281 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n285 = n282 ? n284 : n281;
  /*# pemu_top.vhdl:56:17 */
  assign n286 = snap[63]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n288 = n285 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n289 = n286 ? n288 : n285;
  /*# pemu_top.vhdl:56:17 */
  assign n290 = snap[62]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n292 = n289 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n293 = n290 ? n292 : n289;
  /*# pemu_top.vhdl:56:17 */
  assign n294 = snap[61]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n296 = n293 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n297 = n294 ? n296 : n293;
  /*# pemu_top.vhdl:56:17 */
  assign n298 = snap[60]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n300 = n297 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n301 = n298 ? n300 : n297;
  /*# pemu_top.vhdl:56:17 */
  assign n302 = snap[59]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n304 = n301 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n305 = n302 ? n304 : n301;
  /*# pemu_top.vhdl:56:17 */
  assign n306 = snap[58]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n308 = n305 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n309 = n306 ? n308 : n305;
  /*# pemu_top.vhdl:56:17 */
  assign n310 = snap[57]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n312 = n309 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n313 = n310 ? n312 : n309;
  /*# pemu_top.vhdl:56:17 */
  assign n314 = snap[56]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n316 = n313 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n317 = n314 ? n316 : n313;
  /*# pemu_top.vhdl:56:17 */
  assign n318 = snap[55]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n320 = n317 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n321 = n318 ? n320 : n317;
  /*# pemu_top.vhdl:56:17 */
  assign n322 = snap[54]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n324 = n321 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n325 = n322 ? n324 : n321;
  /*# pemu_top.vhdl:56:17 */
  assign n326 = snap[53]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n328 = n325 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n329 = n326 ? n328 : n325;
  /*# pemu_top.vhdl:56:17 */
  assign n330 = snap[52]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n332 = n329 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n333 = n330 ? n332 : n329;
  /*# pemu_top.vhdl:56:17 */
  assign n334 = snap[51]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n336 = n333 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n337 = n334 ? n336 : n333;
  /*# pemu_top.vhdl:56:17 */
  assign n338 = snap[50]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n340 = n337 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n341 = n338 ? n340 : n337;
  /*# pemu_top.vhdl:56:17 */
  assign n342 = snap[49]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n344 = n341 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n345 = n342 ? n344 : n341;
  /*# pemu_top.vhdl:56:17 */
  assign n346 = snap[48]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n348 = n345 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n349 = n346 ? n348 : n345;
  /*# pemu_top.vhdl:56:17 */
  assign n357 = snap[95]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n360 = n357 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n362 = snap[94]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n364 = n360 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n365 = n362 ? n364 : n360;
  /*# pemu_top.vhdl:56:17 */
  assign n366 = snap[93]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n368 = n365 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n369 = n366 ? n368 : n365;
  /*# pemu_top.vhdl:56:17 */
  assign n370 = snap[92]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n372 = n369 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n373 = n370 ? n372 : n369;
  /*# pemu_top.vhdl:56:17 */
  assign n374 = snap[91]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n376 = n373 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n377 = n374 ? n376 : n373;
  /*# pemu_top.vhdl:56:17 */
  assign n378 = snap[90]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n380 = n377 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n381 = n378 ? n380 : n377;
  /*# pemu_top.vhdl:56:17 */
  assign n382 = snap[89]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n384 = n381 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n385 = n382 ? n384 : n381;
  /*# pemu_top.vhdl:56:17 */
  assign n386 = snap[88]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n388 = n385 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n389 = n386 ? n388 : n385;
  /*# pemu_top.vhdl:56:17 */
  assign n390 = snap[87]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n392 = n389 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n393 = n390 ? n392 : n389;
  /*# pemu_top.vhdl:56:17 */
  assign n394 = snap[86]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n396 = n393 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n397 = n394 ? n396 : n393;
  /*# pemu_top.vhdl:56:17 */
  assign n398 = snap[85]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n400 = n397 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n401 = n398 ? n400 : n397;
  /*# pemu_top.vhdl:56:17 */
  assign n402 = snap[84]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n404 = n401 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n405 = n402 ? n404 : n401;
  /*# pemu_top.vhdl:56:17 */
  assign n406 = snap[83]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n408 = n405 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n409 = n406 ? n408 : n405;
  /*# pemu_top.vhdl:56:17 */
  assign n410 = snap[82]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n412 = n409 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n413 = n410 ? n412 : n409;
  /*# pemu_top.vhdl:56:17 */
  assign n414 = snap[81]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n416 = n413 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n417 = n414 ? n416 : n413;
  /*# pemu_top.vhdl:56:17 */
  assign n418 = snap[80]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n420 = n417 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n421 = n418 ? n420 : n417;
  /*# pemu_top.vhdl:56:17 */
  assign n422 = snap[79]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n424 = n421 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n425 = n422 ? n424 : n421;
  /*# pemu_top.vhdl:56:17 */
  assign n426 = snap[78]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n428 = n425 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n429 = n426 ? n428 : n425;
  /*# pemu_top.vhdl:56:17 */
  assign n430 = snap[77]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n432 = n429 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n433 = n430 ? n432 : n429;
  /*# pemu_top.vhdl:56:17 */
  assign n434 = snap[76]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n436 = n433 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n437 = n434 ? n436 : n433;
  /*# pemu_top.vhdl:56:17 */
  assign n438 = snap[75]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n440 = n437 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n441 = n438 ? n440 : n437;
  /*# pemu_top.vhdl:56:17 */
  assign n442 = snap[74]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n444 = n441 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n445 = n442 ? n444 : n441;
  /*# pemu_top.vhdl:56:17 */
  assign n446 = snap[73]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n448 = n445 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n449 = n446 ? n448 : n445;
  /*# pemu_top.vhdl:56:17 */
  assign n450 = snap[72]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n452 = n449 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n453 = n450 ? n452 : n449;
  /*# pemu_top.vhdl:56:17 */
  assign n461 = snap[119]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n464 = n461 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n466 = snap[118]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n468 = n464 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n469 = n466 ? n468 : n464;
  /*# pemu_top.vhdl:56:17 */
  assign n470 = snap[117]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n472 = n469 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n473 = n470 ? n472 : n469;
  /*# pemu_top.vhdl:56:17 */
  assign n474 = snap[116]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n476 = n473 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n477 = n474 ? n476 : n473;
  /*# pemu_top.vhdl:56:17 */
  assign n478 = snap[115]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n480 = n477 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n481 = n478 ? n480 : n477;
  /*# pemu_top.vhdl:56:17 */
  assign n482 = snap[114]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n484 = n481 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n485 = n482 ? n484 : n481;
  /*# pemu_top.vhdl:56:17 */
  assign n486 = snap[113]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n488 = n485 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n489 = n486 ? n488 : n485;
  /*# pemu_top.vhdl:56:17 */
  assign n490 = snap[112]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n492 = n489 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n493 = n490 ? n492 : n489;
  /*# pemu_top.vhdl:56:17 */
  assign n494 = snap[111]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n496 = n493 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n497 = n494 ? n496 : n493;
  /*# pemu_top.vhdl:56:17 */
  assign n498 = snap[110]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n500 = n497 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n501 = n498 ? n500 : n497;
  /*# pemu_top.vhdl:56:17 */
  assign n502 = snap[109]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n504 = n501 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n505 = n502 ? n504 : n501;
  /*# pemu_top.vhdl:56:17 */
  assign n506 = snap[108]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n508 = n505 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n509 = n506 ? n508 : n505;
  /*# pemu_top.vhdl:56:17 */
  assign n510 = snap[107]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n512 = n509 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n513 = n510 ? n512 : n509;
  /*# pemu_top.vhdl:56:17 */
  assign n514 = snap[106]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n516 = n513 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n517 = n514 ? n516 : n513;
  /*# pemu_top.vhdl:56:17 */
  assign n518 = snap[105]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n520 = n517 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n521 = n518 ? n520 : n517;
  /*# pemu_top.vhdl:56:17 */
  assign n522 = snap[104]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n524 = n521 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n525 = n522 ? n524 : n521;
  /*# pemu_top.vhdl:56:17 */
  assign n526 = snap[103]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n528 = n525 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n529 = n526 ? n528 : n525;
  /*# pemu_top.vhdl:56:17 */
  assign n530 = snap[102]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n532 = n529 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n533 = n530 ? n532 : n529;
  /*# pemu_top.vhdl:56:17 */
  assign n534 = snap[101]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n536 = n533 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n537 = n534 ? n536 : n533;
  /*# pemu_top.vhdl:56:17 */
  assign n538 = snap[100]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n540 = n537 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n541 = n538 ? n540 : n537;
  /*# pemu_top.vhdl:56:17 */
  assign n542 = snap[99]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n544 = n541 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n545 = n542 ? n544 : n541;
  /*# pemu_top.vhdl:56:17 */
  assign n546 = snap[98]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n548 = n545 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n549 = n546 ? n548 : n545;
  /*# pemu_top.vhdl:56:17 */
  assign n550 = snap[97]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n552 = n549 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n553 = n550 ? n552 : n549;
  /*# pemu_top.vhdl:56:17 */
  assign n554 = snap[96]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n556 = n553 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n557 = n554 ? n556 : n553;
  /*# pemu_top.vhdl:56:17 */
  assign n565 = snap[143]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n568 = n565 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n570 = snap[142]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n572 = n568 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n573 = n570 ? n572 : n568;
  /*# pemu_top.vhdl:56:17 */
  assign n574 = snap[141]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n576 = n573 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n577 = n574 ? n576 : n573;
  /*# pemu_top.vhdl:56:17 */
  assign n578 = snap[140]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n580 = n577 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n581 = n578 ? n580 : n577;
  /*# pemu_top.vhdl:56:17 */
  assign n582 = snap[139]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n584 = n581 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n585 = n582 ? n584 : n581;
  /*# pemu_top.vhdl:56:17 */
  assign n586 = snap[138]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n588 = n585 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n589 = n586 ? n588 : n585;
  /*# pemu_top.vhdl:56:17 */
  assign n590 = snap[137]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n592 = n589 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n593 = n590 ? n592 : n589;
  /*# pemu_top.vhdl:56:17 */
  assign n594 = snap[136]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n596 = n593 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n597 = n594 ? n596 : n593;
  /*# pemu_top.vhdl:56:17 */
  assign n598 = snap[135]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n600 = n597 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n601 = n598 ? n600 : n597;
  /*# pemu_top.vhdl:56:17 */
  assign n602 = snap[134]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n604 = n601 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n605 = n602 ? n604 : n601;
  /*# pemu_top.vhdl:56:17 */
  assign n606 = snap[133]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n608 = n605 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n609 = n606 ? n608 : n605;
  /*# pemu_top.vhdl:56:17 */
  assign n610 = snap[132]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n612 = n609 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n613 = n610 ? n612 : n609;
  /*# pemu_top.vhdl:56:17 */
  assign n614 = snap[131]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n616 = n613 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n617 = n614 ? n616 : n613;
  /*# pemu_top.vhdl:56:17 */
  assign n618 = snap[130]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n620 = n617 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n621 = n618 ? n620 : n617;
  /*# pemu_top.vhdl:56:17 */
  assign n622 = snap[129]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n624 = n621 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n625 = n622 ? n624 : n621;
  /*# pemu_top.vhdl:56:17 */
  assign n626 = snap[128]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n628 = n625 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n629 = n626 ? n628 : n625;
  /*# pemu_top.vhdl:56:17 */
  assign n630 = snap[127]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n632 = n629 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n633 = n630 ? n632 : n629;
  /*# pemu_top.vhdl:56:17 */
  assign n634 = snap[126]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n636 = n633 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n637 = n634 ? n636 : n633;
  /*# pemu_top.vhdl:56:17 */
  assign n638 = snap[125]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n640 = n637 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n641 = n638 ? n640 : n637;
  /*# pemu_top.vhdl:56:17 */
  assign n642 = snap[124]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n644 = n641 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n645 = n642 ? n644 : n641;
  /*# pemu_top.vhdl:56:17 */
  assign n646 = snap[123]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n648 = n645 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n649 = n646 ? n648 : n645;
  /*# pemu_top.vhdl:56:17 */
  assign n650 = snap[122]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n652 = n649 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n653 = n650 ? n652 : n649;
  /*# pemu_top.vhdl:56:17 */
  assign n654 = snap[121]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n656 = n653 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n657 = n654 ? n656 : n653;
  /*# pemu_top.vhdl:56:17 */
  assign n658 = snap[120]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n660 = n657 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n661 = n658 ? n660 : n657;
  /*# pemu_top.vhdl:56:17 */
  assign n669 = snap[167]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n672 = n669 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n674 = snap[166]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n676 = n672 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n677 = n674 ? n676 : n672;
  /*# pemu_top.vhdl:56:17 */
  assign n678 = snap[165]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n680 = n677 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n681 = n678 ? n680 : n677;
  /*# pemu_top.vhdl:56:17 */
  assign n682 = snap[164]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n684 = n681 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n685 = n682 ? n684 : n681;
  /*# pemu_top.vhdl:56:17 */
  assign n686 = snap[163]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n688 = n685 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n689 = n686 ? n688 : n685;
  /*# pemu_top.vhdl:56:17 */
  assign n690 = snap[162]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n692 = n689 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n693 = n690 ? n692 : n689;
  /*# pemu_top.vhdl:56:17 */
  assign n694 = snap[161]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n696 = n693 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n697 = n694 ? n696 : n693;
  /*# pemu_top.vhdl:56:17 */
  assign n698 = snap[160]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n700 = n697 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n701 = n698 ? n700 : n697;
  /*# pemu_top.vhdl:56:17 */
  assign n702 = snap[159]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n704 = n701 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n705 = n702 ? n704 : n701;
  /*# pemu_top.vhdl:56:17 */
  assign n706 = snap[158]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n708 = n705 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n709 = n706 ? n708 : n705;
  /*# pemu_top.vhdl:56:17 */
  assign n710 = snap[157]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n712 = n709 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n713 = n710 ? n712 : n709;
  /*# pemu_top.vhdl:56:17 */
  assign n714 = snap[156]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n716 = n713 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n717 = n714 ? n716 : n713;
  /*# pemu_top.vhdl:56:17 */
  assign n718 = snap[155]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n720 = n717 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n721 = n718 ? n720 : n717;
  /*# pemu_top.vhdl:56:17 */
  assign n722 = snap[154]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n724 = n721 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n725 = n722 ? n724 : n721;
  /*# pemu_top.vhdl:56:17 */
  assign n726 = snap[153]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n728 = n725 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n729 = n726 ? n728 : n725;
  /*# pemu_top.vhdl:56:17 */
  assign n730 = snap[152]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n732 = n729 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n733 = n730 ? n732 : n729;
  /*# pemu_top.vhdl:56:17 */
  assign n734 = snap[151]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n736 = n733 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n737 = n734 ? n736 : n733;
  /*# pemu_top.vhdl:56:17 */
  assign n738 = snap[150]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n740 = n737 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n741 = n738 ? n740 : n737;
  /*# pemu_top.vhdl:56:17 */
  assign n742 = snap[149]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n744 = n741 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n745 = n742 ? n744 : n741;
  /*# pemu_top.vhdl:56:17 */
  assign n746 = snap[148]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n748 = n745 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n749 = n746 ? n748 : n745;
  /*# pemu_top.vhdl:56:17 */
  assign n750 = snap[147]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n752 = n749 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n753 = n750 ? n752 : n749;
  /*# pemu_top.vhdl:56:17 */
  assign n754 = snap[146]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n756 = n753 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n757 = n754 ? n756 : n753;
  /*# pemu_top.vhdl:56:17 */
  assign n758 = snap[145]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n760 = n757 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n761 = n758 ? n760 : n757;
  /*# pemu_top.vhdl:56:17 */
  assign n762 = snap[144]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n764 = n761 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n765 = n762 ? n764 : n761;
  /*# pemu_top.vhdl:56:17 */
  assign n773 = snap[191]; // extract
  /*# pemu_top.vhdl:56:13 */
  assign n776 = n773 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:56:17 */
  assign n778 = snap[190]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n780 = n776 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n781 = n778 ? n780 : n776;
  /*# pemu_top.vhdl:56:17 */
  assign n782 = snap[189]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n784 = n781 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n785 = n782 ? n784 : n781;
  /*# pemu_top.vhdl:56:17 */
  assign n786 = snap[188]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n788 = n785 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n789 = n786 ? n788 : n785;
  /*# pemu_top.vhdl:56:17 */
  assign n790 = snap[187]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n792 = n789 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n793 = n790 ? n792 : n789;
  /*# pemu_top.vhdl:56:17 */
  assign n794 = snap[186]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n796 = n793 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n797 = n794 ? n796 : n793;
  /*# pemu_top.vhdl:56:17 */
  assign n798 = snap[185]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n800 = n797 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n801 = n798 ? n800 : n797;
  /*# pemu_top.vhdl:56:17 */
  assign n802 = snap[184]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n804 = n801 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n805 = n802 ? n804 : n801;
  /*# pemu_top.vhdl:56:17 */
  assign n806 = snap[183]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n808 = n805 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n809 = n806 ? n808 : n805;
  /*# pemu_top.vhdl:56:17 */
  assign n810 = snap[182]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n812 = n809 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n813 = n810 ? n812 : n809;
  /*# pemu_top.vhdl:56:17 */
  assign n814 = snap[181]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n816 = n813 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n817 = n814 ? n816 : n813;
  /*# pemu_top.vhdl:56:17 */
  assign n818 = snap[180]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n820 = n817 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n821 = n818 ? n820 : n817;
  /*# pemu_top.vhdl:56:17 */
  assign n822 = snap[179]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n824 = n821 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n825 = n822 ? n824 : n821;
  /*# pemu_top.vhdl:56:17 */
  assign n826 = snap[178]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n828 = n825 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n829 = n826 ? n828 : n825;
  /*# pemu_top.vhdl:56:17 */
  assign n830 = snap[177]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n832 = n829 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n833 = n830 ? n832 : n829;
  /*# pemu_top.vhdl:56:17 */
  assign n834 = snap[176]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n836 = n833 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n837 = n834 ? n836 : n833;
  /*# pemu_top.vhdl:56:17 */
  assign n838 = snap[175]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n840 = n837 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n841 = n838 ? n840 : n837;
  /*# pemu_top.vhdl:56:17 */
  assign n842 = snap[174]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n844 = n841 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n845 = n842 ? n844 : n841;
  /*# pemu_top.vhdl:56:17 */
  assign n846 = snap[173]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n848 = n845 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n849 = n846 ? n848 : n845;
  /*# pemu_top.vhdl:56:17 */
  assign n850 = snap[172]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n852 = n849 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n853 = n850 ? n852 : n849;
  /*# pemu_top.vhdl:56:17 */
  assign n854 = snap[171]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n856 = n853 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n857 = n854 ? n856 : n853;
  /*# pemu_top.vhdl:56:17 */
  assign n858 = snap[170]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n860 = n857 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n861 = n858 ? n860 : n857;
  /*# pemu_top.vhdl:56:17 */
  assign n862 = snap[169]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n864 = n861 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n865 = n862 ? n864 : n861;
  /*# pemu_top.vhdl:56:17 */
  assign n866 = snap[168]; // extract
  /*# pemu_top.vhdl:57:24 */
  assign n868 = n865 + 5'b00001;
  /*# pemu_top.vhdl:56:13 */
  assign n869 = n866 ? n868 : n865;
  /*# pemu_top.vhdl:105:17 */
  assign n871 = armed ? 1'b0 : armed;
  /*# pemu_top.vhdl:105:17 */
  assign n874 = armed ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:105:17 */
  assign n875 = {n141, n245, n349, n453, n557, n661, n765, n869};
  /*# pemu_top.vhdl:105:17 */
  assign n876 = armed ? n875 : grp;
  /*# pemu_top.vhdl:103:17 */
  assign n878 = n37 ? 1'b1 : n871;
  /*# pemu_top.vhdl:103:17 */
  assign n880 = n37 ? 1'b0 : n874;
  /*# pemu_top.vhdl:103:17 */
  assign n882 = n37 ? grp : n876;
  /*# pemu_top.vhdl:113:39 */
  assign n883 = grp[39:35]; // extract
  /*# pemu_top.vhdl:113:29 */
  assign n884 = {11'b0, n883};  // uext
  /*# pemu_top.vhdl:113:53 */
  assign n885 = grp[34:30]; // extract
  /*# pemu_top.vhdl:113:48 */
  assign n886 = {11'b0, n885};  // uext
  /*# pemu_top.vhdl:113:48 */
  assign n887 = n884 + n886;
  /*# pemu_top.vhdl:113:62 */
  assign n888 = grp[29:25]; // extract
  /*# pemu_top.vhdl:113:57 */
  assign n889 = {11'b0, n888};  // uext
  /*# pemu_top.vhdl:113:57 */
  assign n890 = n887 + n889;
  /*# pemu_top.vhdl:113:71 */
  assign n891 = grp[24:20]; // extract
  /*# pemu_top.vhdl:113:66 */
  assign n892 = {11'b0, n891};  // uext
  /*# pemu_top.vhdl:113:66 */
  assign n893 = n890 + n892;
  /*# pemu_top.vhdl:114:32 */
  assign n894 = grp[19:15]; // extract
  /*# pemu_top.vhdl:114:27 */
  assign n895 = {11'b0, n894};  // uext
  /*# pemu_top.vhdl:114:27 */
  assign n896 = n893 + n895;
  /*# pemu_top.vhdl:114:41 */
  assign n897 = grp[14:10]; // extract
  /*# pemu_top.vhdl:114:36 */
  assign n898 = {11'b0, n897};  // uext
  /*# pemu_top.vhdl:114:36 */
  assign n899 = n896 + n898;
  /*# pemu_top.vhdl:114:50 */
  assign n900 = grp[9:5]; // extract
  /*# pemu_top.vhdl:114:45 */
  assign n901 = {11'b0, n900};  // uext
  /*# pemu_top.vhdl:114:45 */
  assign n902 = n899 + n901;
  /*# pemu_top.vhdl:114:59 */
  assign n903 = grp[4:0]; // extract
  /*# pemu_top.vhdl:114:54 */
  assign n904 = {11'b0, n903};  // uext
  /*# pemu_top.vhdl:114:54 */
  assign n905 = n902 + n904;
  /*# pemu_top.vhdl:115:34 */
  assign n907 = hits + 16'b0000000000000001;
  /*# pemu_top.vhdl:112:17 */
  assign n908 = ev ? n905 : code;
  /*# pemu_top.vhdl:112:17 */
  assign n909 = ev ? n907 : hits;
  /*# pemu_top.vhdl:119:49 */
  assign n910 = addr[7:6]; // extract
  /*# pemu_top.vhdl:120:26 */
  assign n912 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:121:25 */
  assign n914 = n912 == 31'b0000000000000001000000000000000;
  /*# pemu_top.vhdl:122:25 */
  assign n916 = n912 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:123:25 */
  assign n918 = n912 == 31'b0000000000000001000000000000010;
  /*# pemu_top.vhdl:124:25 */
  assign n920 = n912 == 31'b0000000000000001000000000000011;
  /*# pemu_top.vhdl:120:21 */
  assign n921 = {n920, n918, n916, n914};
  /*# pemu_top.vhdl:120:21 */
  always @*
    case (n921)
      4'b1000: n924 = hits;
      4'b0100: n924 = code;
      4'b0010: n924 = scratch;
      4'b0001: n924 = 16'b1100000100001100;
      default: n924 = 16'b0000000000000000;
    endcase
  /*# pemu_top.vhdl:117:17 */
  assign n925 = re ? prog_sel : from_prog;
  /*# pemu_top.vhdl:117:17 */
  assign n926 = re ? n910 : bank;
  /*# pemu_top.vhdl:117:17 */
  assign n927 = re ? n924 : reg_dat;
  /*# pemu_top.vhdl:89:13 */
  assign n929 = n31 ? 1'b0 : n925;
  /*# pemu_top.vhdl:89:13 */
  assign n930 = n31 ? bank : n926;
  /*# pemu_top.vhdl:89:13 */
  assign n931 = n31 ? reg_dat : n927;
  /*# pemu_top.vhdl:89:13 */
  assign n933 = n31 ? 16'b0000000000000000 : n35;
  /*# pemu_top.vhdl:89:13 */
  assign n935 = n31 ? 16'b0000000000000000 : n908;
  /*# pemu_top.vhdl:89:13 */
  assign n937 = n31 ? 16'b0000000000000000 : n909;
  /*# pemu_top.vhdl:89:13 */
  assign n939 = n31 ? 1'b0 : n878;
  /*# pemu_top.vhdl:89:13 */
  assign n941 = n31 ? 1'b0 : n880;
  /*# pemu_top.vhdl:89:13 */
  assign n942 = n31 ? grp : n882;
  /*# pemu_top.vhdl:132:20 */
  assign n954 = 2'b11 - bank;
  /*# pemu_top.vhdl:132:26 */
  assign n957 = from_prog ? n971 : reg_dat;
  /*# pemu_top.vhdl:134:26 */
  assign n959 = {7'b0000000, miso};
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n962 <= n929;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n963 <= n930;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n964 <= n931;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n965 <= n933;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n966 <= n935;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n967 <= n937;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n968 <= n939;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n969 <= n941;
  /*# pemu_top.vhdl:88:9 */
  always @(posedge clk)
    n970 <= n942;
  /*# pemu_top.vhdl:132:20 */
  assign n971 = prdata[n954 * 16 +: 16]; //(Bmux)
endmodule

