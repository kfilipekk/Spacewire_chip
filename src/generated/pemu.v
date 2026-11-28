module engine_Brtl
  (input  clk,
   input  rst_n,
   input  [4:0] \cfg[in_base] ,
   input  [4:0] \cfg[out_base] ,
   input  [4:0] \cfg[set_base] ,
   input  [4:0] \cfg[side_base] ,
   input  [4:0] \cfg[jmp_pin] ,
   input  [5:0] \cfg[out_count] ,
   input  [2:0] \cfg[set_count] ,
   input  [1:0] \cfg[side_n] ,
   input  \cfg[side_opt] ,
   input  \cfg[in_right] ,
   input  \cfg[out_right] ,
   input  \cfg[pair] ,
   input  [5:0] \cfg[wrap_top] ,
   input  [5:0] \cfg[wrap_bottom] ,
   input  [5:0] \cfg[push_thresh] ,
   input  [5:0] \cfg[pull_thresh] ,
   input  [31:0] \cfg[nco_inc] ,
   input  [31:0] \cfg[lc_poly] ,
   input  \cfg[lc_msb] ,
   input  \cfg[lc_out] ,
   input  \cfg[lc_in] ,
   input  \cfg[lc_nrzi] ,
   input  \cfg[lc_diff] ,
   input  \cfg[lc_ones] ,
   input  [2:0] \cfg[lc_stuff] ,
   input  \cfg[pll_on] ,
   input  [3:0] \cfg[pll_p] ,
   input  [3:0] \cfg[pll_i] ,
   input  enable,
   input  restart,
   input  [5:0] start_pc,
   output [5:0] pc_out,
   input  [15:0] instr,
   input  [31:0] vis,
   input  [31:0] prev,
   input  [31:0] pins_now,
   input  [31:0] tb24,
   input  [7:0] irq_in,
   output [31:0] out_mask,
   output [31:0] out_val,
   output [31:0] dir_mask,
   output [31:0] dir_val,
   output [7:0] irq_set,
   output [7:0] irq_clr,
   input  tx_push,
   input  [31:0] tx_data,
   output [2:0] tx_level,
   input  rx_pop,
   output [31:0] rx_data,
   output [2:0] rx_level,
   output [5:0] pc_dbg,
   output f_dbg);
  wire [145:0] n3617;
  wire [499:0] r;
  wire [499:0] rin;
  wire [5:0] n3630;
  wire [5:0] n3631;
  wire n3632;
  wire [2:0] n3633;
  wire [2:0] n3634;
  wire [31:0] n3635;
  wire [4:0] n3690;
  wire [5:0] n3692;
  wire [30:0] n3693;
  wire n3695;
  wire n3700;
  wire n3701;
  wire n3704;
  wire n3705;
  wire n3708;
  wire n3709;
  wire n3710;
  wire n3711;
  wire n3712;
  wire n3713;
  wire [31:0] n3714;
  wire n3715;
  wire n3716;
  wire n3717;
  wire n3718;
  wire [31:0] n3720;
  wire n3722;
  wire [31:0] n3723;
  wire [202:0] n3724;
  wire [31:0] n3727;
  wire n3729;
  wire n3730;
  wire [31:0] n3731;
  wire [32:0] n3733;
  wire [31:0] n3734;
  wire [31:0] n3735;
  wire [31:0] n3736;
  wire [32:0] n3738;
  wire [32:0] n3739;
  wire n3740;
  wire [31:0] n3741;
  wire n3742;
  wire n3743;
  wire [223:0] n3744;
  wire [7:0] n3745;
  wire [499:0] n3746;
  wire [31:0] n3747;
  wire [31:0] n3749;
  wire [223:0] n3750;
  wire [7:0] n3751;
  wire [499:0] n3752;
  wire [31:0] n3753;
  wire [3:0] n3754;
  wire [30:0] n3755;
  wire [31:0] n3756;
  wire [31:0] n3757;
  wire [3:0] n3758;
  wire [30:0] n3759;
  wire n3761;
  wire [31:0] n3762;
  wire [3:0] n3763;
  wire [30:0] n3764;
  wire [31:0] n3765;
  wire [31:0] n3766;
  wire [31:0] n3767;
  wire [31:0] n3768;
  wire [31:0] n3769;
  wire n3771;
  wire [31:0] n3773;
  wire [31:0] n3774;
  wire n3776;
  wire [7:0] n3777;
  wire [223:0] n3778;
  wire n3781;
  wire [2:0] n3785;
  wire [3:0] n3787;
  wire [3:0] n3789;
  wire [30:0] n3790;
  wire n3792;
  wire [3:0] n3793;
  wire [3:0] n3795;
  wire [1:0] n3796;
  wire [2:0] n3798;
  wire n3799;
  wire [31:0] n3800;
  wire [31:0] n3802;
  wire [2:0] n3803;
  wire [2:0] n3804;
  wire [30:0] n3805;
  wire [3:0] n3807;
  wire [3:0] n3808;
  wire [31:0] n3809;
  wire [31:0] n3811;
  wire [30:0] n3812;
  wire [3:0] n3813;
  wire [31:0] n3814;
  wire n3816;
  wire n3817;
  wire [31:0] n3818;
  wire n3820;
  wire n3821;
  wire [1:0] n3822;
  wire [1:0] n3826;
  wire n3831;
  wire [3:0] n3832;
  wire [1:0] n3833;
  wire [30:0] n3834;
  wire n3836;
  wire n3837;
  wire [4:0] n3839;
  wire [1:0] n3840;
  wire [30:0] n3841;
  wire [31:0] n3848;
  wire n3850;
  wire [31:0] n3851;
  wire n3853;
  wire [31:0] n3855;
  wire [31:0] n3857;
  wire [31:0] n3859;
  wire [31:0] n3861;
  wire [30:0] n3863;
  wire [4:0] n3866;
  wire [1:0] n3867;
  wire [30:0] n3868;
  wire [31:0] n3869;
  wire [31:0] n3875;
  wire n3877;
  wire [31:0] n3878;
  wire n3880;
  wire [31:0] n3882;
  wire [31:0] n3884;
  wire [31:0] n3886;
  wire [31:0] n3888;
  wire [31:0] n3890;
  wire [30:0] n3891;
  wire [31:0] n3894;
  wire [31:0] n3896;
  wire [4:0] n3897;
  wire [30:0] n3898;
  wire [4:0] n3900;
  wire [30:0] n3901;
  wire n3903;
  wire [5:0] n3905;
  wire [4:0] n3906;
  wire [5:0] n3908;
  wire [31:0] n3909;
  wire n3911;
  wire [31:0] n3913;
  wire [30:0] n3914;
  wire [31:0] n3916;
  wire [31:0] n3918;
  wire [2:0] n3920;
  wire [30:0] n3921;
  wire [31:0] n3922;
  wire [31:0] n3923;
  wire [31:0] n3924;
  wire [31:0] n3925;
  wire n3931;
  wire n3933;
  wire n3935;
  wire n3938;
  wire n3940;
  wire n3942;
  wire n3944;
  wire [6:0] n3945;
  reg [31:0] n3946;
  wire [31:0] n3947;
  wire n3949;
  wire [2:0] n3950;
  wire [30:0] n3951;
  wire n3953;
  wire n3954;
  wire [4:0] n3955;
  wire [30:0] n3956;
  wire n3958;
  wire n3959;
  wire n3960;
  wire n3961;
  wire n3963;
  wire n3967;
  wire n3968;
  wire n3969;
  wire n3970;
  wire n3971;
  wire n3972;
  wire n3973;
  wire n3974;
  wire n3975;
  wire [30:0] n3976;
  wire n3978;
  wire [31:0] n3980;
  wire n3982;
  wire n3983;
  wire n3984;
  wire n3985;
  wire [31:0] n3986;
  wire n3988;
  wire [31:0] n3989;
  wire [31:0] n3990;
  wire [31:0] n3991;
  wire n3998;
  wire n4001;
  wire n4003;
  wire n4005;
  wire n4007;
  wire n4009;
  wire n4011;
  wire n4013;
  wire n4015;
  wire n4017;
  wire n4019;
  wire n4021;
  wire n4023;
  wire n4025;
  wire n4027;
  wire n4029;
  wire n4031;
  wire n4033;
  wire n4035;
  wire n4037;
  wire n4039;
  wire n4041;
  wire n4043;
  wire n4045;
  wire n4047;
  wire n4049;
  wire n4051;
  wire n4053;
  wire n4055;
  wire n4057;
  wire n4059;
  wire n4061;
  wire [31:0] n4062;
  wire [31:0] n4063;
  wire [30:0] n4064;
  wire [31:0] n4065;
  wire n4072;
  wire n4075;
  wire n4077;
  wire n4079;
  wire n4081;
  wire n4083;
  wire n4085;
  wire n4087;
  wire n4089;
  wire n4091;
  wire n4093;
  wire n4095;
  wire n4097;
  wire n4099;
  wire n4101;
  wire n4103;
  wire n4105;
  wire n4107;
  wire n4109;
  wire n4111;
  wire n4113;
  wire n4115;
  wire n4117;
  wire n4119;
  wire n4121;
  wire n4123;
  wire n4125;
  wire n4127;
  wire n4129;
  wire n4131;
  wire n4133;
  wire n4135;
  wire [31:0] n4136;
  wire [31:0] n4137;
  wire [31:0] n4138;
  wire n4140;
  wire [31:0] n4141;
  wire [31:0] n4142;
  wire [31:0] n4143;
  wire n4151;
  wire n4154;
  wire n4156;
  wire n4158;
  wire n4160;
  wire n4162;
  wire n4164;
  wire n4166;
  wire n4168;
  wire n4170;
  wire n4172;
  wire n4174;
  wire n4176;
  wire n4178;
  wire n4180;
  wire n4182;
  wire n4184;
  wire n4186;
  wire n4188;
  wire n4190;
  wire n4192;
  wire n4194;
  wire n4196;
  wire n4198;
  wire n4200;
  wire n4202;
  wire n4204;
  wire n4206;
  wire n4208;
  wire n4210;
  wire n4212;
  wire n4214;
  wire [31:0] n4215;
  wire [31:0] n4216;
  wire [31:0] n4218;
  wire [30:0] n4219;
  wire [31:0] n4220;
  wire [31:0] n4221;
  wire n4223;
  wire [31:0] n4224;
  wire n4231;
  wire n4234;
  wire n4236;
  wire n4238;
  wire n4240;
  wire n4242;
  wire n4244;
  wire n4246;
  wire n4248;
  wire n4250;
  wire n4252;
  wire n4254;
  wire n4256;
  wire n4258;
  wire n4260;
  wire n4262;
  wire n4264;
  wire n4266;
  wire n4268;
  wire n4270;
  wire n4272;
  wire n4274;
  wire n4276;
  wire n4278;
  wire n4280;
  wire n4282;
  wire n4284;
  wire n4286;
  wire n4288;
  wire n4290;
  wire n4292;
  wire n4294;
  wire [31:0] n4295;
  wire [5:0] n4296;
  wire [5:0] n4297;
  wire [2:0] n4298;
  wire [30:0] n4299;
  wire n4301;
  wire [31:0] n4302;
  wire n4304;
  wire n4306;
  wire [31:0] n4307;
  wire n4309;
  wire [31:0] n4310;
  wire [31:0] n4312;
  wire n4314;
  wire [31:0] n4315;
  wire n4317;
  wire n4319;
  wire [31:0] n4320;
  wire n4322;
  wire [31:0] n4323;
  wire [31:0] n4325;
  wire n4327;
  wire [31:0] n4328;
  wire [31:0] n4329;
  wire n4330;
  wire n4332;
  wire [4:0] n4333;
  wire n4338;
  wire n4339;
  wire [6:0] n4341;
  wire [31:0] n4342;
  reg [31:0] n4343;
  wire [31:0] n4344;
  reg [31:0] n4345;
  wire n4346;
  reg n4347;
  reg n4349;
  wire n4351;
  wire [2:0] n4352;
  wire [1:0] n4354;
  wire [30:0] n4355;
  wire [4:0] n4356;
  wire n4360;
  wire n4361;
  wire n4363;
  wire [4:0] n4364;
  wire n4368;
  wire n4369;
  wire n4371;
  wire n4374;
  wire n4375;
  wire n4376;
  wire n4377;
  localparam [7:0] n4379 = 8'b00000000;
  wire [7:0] n4383;
  wire n4385;
  wire [5:0] n4386;
  wire [30:0] n4387;
  wire n4389;
  wire [31:0] n4390;
  wire [31:0] n4391;
  wire n4393;
  wire n4395;
  wire n4397;
  wire [2:0] n4398;
  wire [30:0] n4399;
  wire n4401;
  wire n4403;
  wire [2:0] n4404;
  wire [30:0] n4405;
  wire n4407;
  wire n4409;
  wire [4:0] n4410;
  reg n4412;
  wire [2:0] n4414;
  reg n4415;
  reg [7:0] n4417;
  wire n4419;
  wire n4421;
  wire [2:0] n4422;
  wire [30:0] n4423;
  wire n4425;
  wire n4427;
  wire [31:0] n4428;
  wire [31:0] n4429;
  wire [31:0] n4430;
  wire [31:0] n4431;
  wire [31:0] n4432;
  wire n4437;
  wire [31:0] n4438;
  wire [31:0] n4440;
  wire n4441;
  wire n4442;
  wire [31:0] n4443;
  wire [31:0] n4444;
  wire [31:0] n4445;
  wire [31:0] n4446;
  wire [31:0] n4448;
  wire n4449;
  wire n4450;
  wire [31:0] n4451;
  wire [31:0] n4452;
  wire [31:0] n4453;
  wire [31:0] n4454;
  wire [2:0] n4460;
  wire n4462;
  wire n4463;
  wire n4464;
  wire n4465;
  wire n4466;
  wire n4467;
  wire n4468;
  wire n4469;
  wire [30:0] n4470;
  wire n4472;
  wire [2:0] n4474;
  wire [2:0] n4475;
  wire [2:0] n4477;
  wire [2:0] n4479;
  wire [2:0] n4480;
  wire [30:0] n4481;
  wire n4483;
  wire [69:0] n4484;
  wire [121:0] n4485;
  wire [133:0] n4486;
  wire [499:0] n4487;
  wire [2:0] n4488;
  wire [2:0] n4489;
  wire n4490;
  wire n4491;
  wire n4493;
  wire n4494;
  wire [35:0] n4495;
  wire n4497;
  wire [35:0] n4498;
  wire [35:0] n4499;
  wire [5:0] n4500;
  wire [6:0] n4501;
  wire [6:0] n4503;
  wire [6:0] n4504;
  wire [30:0] n4505;
  wire n4507;
  wire [5:0] n4509;
  wire [5:0] n4511;
  wire [5:0] n4512;
  wire n4514;
  wire [31:0] n4515;
  wire [31:0] n4516;
  wire [31:0] n4517;
  wire [31:0] n4518;
  wire [5:0] n4519;
  wire [6:0] n4520;
  wire [6:0] n4522;
  wire [6:0] n4523;
  wire [30:0] n4524;
  wire n4526;
  wire [5:0] n4528;
  wire [5:0] n4530;
  wire [5:0] n4531;
  wire [2:0] n4532;
  wire [30:0] n4533;
  wire n4534;
  wire [31:0] n4535;
  wire n4537;
  wire n4538;
  wire n4540;
  wire n4544;
  wire [31:0] n4545;
  wire [31:0] n4547;
  wire n4548;
  wire n4549;
  wire [31:0] n4550;
  wire [31:0] n4551;
  wire [31:0] n4552;
  wire [31:0] n4553;
  wire [31:0] n4555;
  wire n4556;
  wire n4557;
  wire [31:0] n4558;
  wire [31:0] n4559;
  wire [31:0] n4560;
  wire [31:0] n4561;
  wire [2:0] n4567;
  wire n4569;
  wire n4570;
  wire n4571;
  wire n4572;
  wire n4573;
  wire n4574;
  wire n4575;
  wire n4576;
  wire [30:0] n4577;
  wire n4579;
  wire [2:0] n4581;
  wire [2:0] n4582;
  wire [2:0] n4584;
  wire [2:0] n4586;
  wire [2:0] n4587;
  wire [30:0] n4588;
  wire n4590;
  wire [101:0] n4591;
  wire [5:0] n4592;
  wire [77:0] n4593;
  wire [133:0] n4594;
  wire [499:0] n4595;
  wire [2:0] n4596;
  wire [2:0] n4597;
  wire n4598;
  wire n4599;
  wire n4601;
  wire n4602;
  wire n4604;
  wire n4610;
  wire n4611;
  wire n4612;
  wire n4613;
  wire n4614;
  wire n4615;
  wire [31:0] n4646;
  wire n4648;
  wire [4:0] n4650;
  wire [4:0] n4654;
  wire [4:0] n4657;
  wire [5:0] n4660;
  wire [36:0] n4666;
  wire n4668;
  wire [35:0] n4669;
  wire [36:0] n4670;
  wire [36:0] n4671;
  wire n4672;
  wire [5:0] n4673;
  wire [31:0] n4674;
  wire n4676;
  wire n4678;
  wire n4680;
  wire [4:0] n4682;
  wire n4687;
  wire [5:0] n4688;
  wire n4690;
  wire n4692;
  wire n4695;
  wire [6:0] n4696;
  wire [31:0] n4697;
  reg [31:0] n4698;
  wire [31:0] n4699;
  reg [31:0] n4700;
  wire [31:0] n4701;
  reg [31:0] n4702;
  wire [5:0] n4703;
  reg [5:0] n4704;
  wire [31:0] n4705;
  reg [31:0] n4706;
  wire n4707;
  reg n4708;
  wire [35:0] n4709;
  wire [36:0] n4710;
  reg [36:0] n4711;
  reg [5:0] n4712;
  reg n4715;
  reg n4719;
  reg n4723;
  reg [4:0] n4725;
  reg [5:0] n4727;
  reg [31:0] n4729;
  wire n4731;
  wire [1:0] n4732;
  wire [30:0] n4733;
  wire n4734;
  wire [5:0] n4735;
  wire [5:0] n4736;
  wire n4737;
  wire n4738;
  wire n4739;
  wire [2:0] n4740;
  wire [30:0] n4741;
  wire n4743;
  wire n4744;
  wire [31:0] n4748;
  wire [31:0] n4749;
  wire [5:0] n4750;
  wire [5:0] n4751;
  wire n4752;
  wire n4753;
  wire n4756;
  wire [31:0] n4757;
  wire [31:0] n4760;
  wire [5:0] n4761;
  wire n4762;
  wire n4763;
  wire n4765;
  wire n4768;
  wire [31:0] n4770;
  wire [31:0] n4771;
  wire [31:0] n4772;
  wire [5:0] n4773;
  wire [5:0] n4774;
  wire n4776;
  wire n4778;
  wire n4780;
  wire [31:0] n4782;
  wire n4784;
  wire n4785;
  wire [5:0] n4786;
  wire [5:0] n4787;
  wire n4788;
  wire n4789;
  wire n4790;
  wire [2:0] n4791;
  wire [30:0] n4792;
  wire n4794;
  wire n4795;
  wire [31:0] n4796;
  wire [31:0] n4798;
  wire [31:0] n4799;
  wire [5:0] n4800;
  wire [5:0] n4801;
  wire n4804;
  wire [31:0] n4805;
  wire [31:0] n4807;
  wire [5:0] n4808;
  wire n4810;
  wire n4813;
  wire [31:0] n4814;
  wire [31:0] n4815;
  wire [5:0] n4816;
  wire [5:0] n4817;
  wire n4819;
  wire n4821;
  wire n4823;
  wire [2:0] n4824;
  wire n4826;
  localparam [7:0] n4828 = 8'b00000000;
  wire n4831;
  wire n4832;
  localparam [7:0] n4834 = 8'b00000000;
  wire n4837;
  wire n4839;
  wire n4840;
  wire n4843;
  wire n4846;
  wire n4848;
  wire n4849;
  wire n4850;
  wire n4851;
  wire [7:0] n4853;
  wire n4854;
  wire n4855;
  wire n4857;
  wire [7:0] n4859;
  wire [7:0] n4861;
  wire n4863;
  wire [2:0] n4864;
  wire [31:0] n4865;
  reg [31:0] n4866;
  wire [31:0] n4867;
  reg [31:0] n4868;
  wire [5:0] n4869;
  reg [5:0] n4870;
  wire [5:0] n4871;
  reg [5:0] n4872;
  wire n4873;
  reg n4874;
  wire n4875;
  reg n4876;
  reg n4878;
  reg [7:0] n4880;
  reg [7:0] n4882;
  reg n4884;
  reg n4886;
  reg [31:0] n4888;
  wire n4891;
  wire [2:0] n4892;
  wire [1:0] n4894;
  wire [2:0] n4896;
  wire [30:0] n4899;
  wire [31:0] n4900;
  wire [31:0] n4901;
  wire [31:0] n4902;
  wire [31:0] n4903;
  wire n4909;
  wire n4911;
  wire n4913;
  wire n4916;
  wire n4918;
  wire n4920;
  wire n4922;
  wire [6:0] n4923;
  reg [31:0] n4924;
  wire [31:0] n4925;
  wire n4927;
  wire n4929;
  wire n4931;
  wire [31:0] n4932;
  wire n4934;
  wire [31:0] n4935;
  wire n4937;
  wire [31:0] n4938;
  wire n4940;
  wire [5:0] n4941;
  wire [31:0] n4942;
  wire n4944;
  wire [31:0] n4945;
  wire n4947;
  wire [31:0] n4948;
  wire n4950;
  wire [19:0] n4951;
  wire [31:0] n4952;
  wire [6:0] n4953;
  reg [31:0] n4955;
  wire n4957;
  wire [31:0] n4958;
  wire n4960;
  wire [31:0] n4961;
  wire n4963;
  wire [31:0] n4964;
  wire n4965;
  wire n4967;
  wire [2:0] n4969;
  wire n4970;
  reg n4971;
  reg [31:0] n4972;
  wire [4:0] n4974;
  wire [5:0] n4975;
  wire n4980;
  wire n4982;
  wire n4984;
  wire n4986;
  wire [5:0] n4987;
  wire n4989;
  wire n4992;
  wire n4995;
  wire [19:0] n4996;
  wire [6:0] n4998;
  wire [31:0] n4999;
  reg [31:0] n5000;
  wire [31:0] n5001;
  reg [31:0] n5002;
  wire [31:0] n5003;
  reg [31:0] n5004;
  wire [31:0] n5005;
  reg [31:0] n5006;
  wire [5:0] n5007;
  reg [5:0] n5008;
  wire [5:0] n5009;
  reg [5:0] n5010;
  wire [31:0] n5011;
  reg [31:0] n5012;
  wire [19:0] n5013;
  reg [19:0] n5014;
  wire [19:0] n5015;
  reg [19:0] n5016;
  reg [5:0] n5017;
  reg n5020;
  reg n5023;
  reg [4:0] n5025;
  reg [5:0] n5027;
  reg [31:0] n5029;
  wire n5031;
  wire [5:0] n5032;
  wire [31:0] n5033;
  wire [2:0] n5034;
  wire [30:0] n5035;
  wire [4:0] n5037;
  wire [2:0] n5038;
  wire [5:0] n5042;
  wire n5044;
  wire n5046;
  wire n5048;
  wire [4:0] n5050;
  wire [2:0] n5051;
  wire [5:0] n5055;
  wire n5057;
  wire [19:0] n5058;
  wire n5061;
  wire [5:0] n5062;
  wire n5065;
  wire [1:0] n5066;
  wire n5069;
  wire n5070;
  wire [6:0] n5071;
  wire [31:0] n5072;
  reg [31:0] n5073;
  wire [31:0] n5074;
  reg [31:0] n5075;
  wire [19:0] n5076;
  reg [19:0] n5077;
  wire [19:0] n5078;
  reg [19:0] n5079;
  wire n5080;
  reg n5081;
  wire [5:0] n5082;
  reg [5:0] n5083;
  wire [1:0] n5084;
  reg [1:0] n5085;
  reg n5086;
  reg n5090;
  reg n5094;
  reg [4:0] n5096;
  reg [5:0] n5098;
  reg [31:0] n5100;
  wire n5102;
  wire [2:0] n5103;
  wire [30:0] n5104;
  wire n5105;
  wire [31:0] n5137;
  wire n5138;
  wire [31:0] n5140;
  wire n5142;
  wire n5143;
  wire n5145;
  wire n5149;
  wire n5150;
  wire n5151;
  wire n5152;
  wire n5153;
  wire n5154;
  wire n5155;
  wire n5157;
  wire n5159;
  wire n5160;
  wire n5167;
  wire n5168;
  wire n5169;
  wire n5170;
  wire n5171;
  wire n5172;
  wire [31:0] n5203;
  wire n5205;
  wire [4:0] n5207;
  wire [4:0] n5211;
  wire [4:0] n5214;
  wire [5:0] n5217;
  wire n5219;
  wire n5220;
  wire n5223;
  wire [4:0] n5225;
  wire [5:0] n5227;
  wire [31:0] n5229;
  wire n5230;
  wire n5237;
  wire n5238;
  wire n5239;
  wire [2:0] n5247;
  wire n5250;
  wire n5251;
  wire [31:0] n5252;
  wire [31:0] n5253;
  wire [31:0] n5254;
  wire n5255;
  wire [31:0] n5256;
  wire [31:0] n5257;
  wire [31:0] n5258;
  wire n5259;
  wire [4:0] n5263;
  wire [3:0] n5264;
  wire [4:0] n5265;
  wire [4:0] n5266;
  wire n5268;
  wire [2:0] n5269;
  wire [31:0] n5270;
  reg [31:0] n5271;
  wire n5272;
  reg n5273;
  reg [31:0] n5274;
  reg [31:0] n5275;
  wire [31:0] n5276;
  reg [31:0] n5277;
  wire [2:0] n5278;
  wire [2:0] n5279;
  reg [2:0] n5280;
  wire n5281;
  wire n5282;
  reg n5283;
  wire n5284;
  reg n5285;
  reg n5287;
  reg [4:0] n5289;
  reg [5:0] n5291;
  reg [31:0] n5293;
  wire [6:0] n5295;
  wire [31:0] n5296;
  reg [31:0] n5297;
  wire [31:0] n5298;
  reg [31:0] n5299;
  wire [31:0] n5300;
  reg [31:0] n5301;
  wire [31:0] n5302;
  reg [31:0] n5303;
  wire [5:0] n5304;
  reg [5:0] n5305;
  wire [5:0] n5306;
  reg [5:0] n5307;
  wire [31:0] n5308;
  reg [31:0] n5309;
  wire [19:0] n5310;
  reg [19:0] n5311;
  wire [19:0] n5312;
  reg [19:0] n5313;
  wire n5314;
  reg n5315;
  wire n5316;
  reg n5317;
  reg [31:0] n5318;
  wire [5:0] n5319;
  reg [5:0] n5320;
  wire [1:0] n5321;
  reg [1:0] n5322;
  reg n5323;
  reg [31:0] n5324;
  wire [31:0] n5325;
  wire [31:0] n5326;
  wire [31:0] n5327;
  reg [31:0] n5328;
  wire [2:0] n5329;
  wire [2:0] n5330;
  wire [2:0] n5331;
  reg [2:0] n5332;
  wire n5333;
  wire n5334;
  wire n5335;
  reg n5336;
  wire n5337;
  reg n5338;
  reg [5:0] n5339;
  reg n5341;
  reg n5344;
  reg [7:0] n5351;
  reg [7:0] n5353;
  reg n5355;
  reg n5357;
  reg [31:0] n5359;
  reg n5366;
  reg n5369;
  reg [4:0] n5371;
  reg [5:0] n5373;
  reg [31:0] n5375;
  wire [30:0] n5378;
  wire [31:0] n5384;
  wire n5386;
  wire [31:0] n5387;
  wire n5389;
  wire [31:0] n5391;
  wire [31:0] n5393;
  wire [31:0] n5395;
  wire [31:0] n5397;
  wire [30:0] n5399;
  wire [30:0] n5402;
  wire [31:0] n5408;
  wire n5410;
  wire [31:0] n5411;
  wire n5413;
  wire [31:0] n5415;
  wire [31:0] n5417;
  wire [31:0] n5419;
  wire [31:0] n5421;
  wire [31:0] n5423;
  wire [30:0] n5424;
  wire [30:0] n5427;
  wire [31:0] n5433;
  wire n5435;
  wire [31:0] n5436;
  wire n5438;
  wire [31:0] n5440;
  wire [31:0] n5442;
  wire [31:0] n5444;
  wire [31:0] n5446;
  wire [30:0] n5448;
  wire [31:0] n5450;
  wire [31:0] n5451;
  wire [30:0] n5453;
  wire [31:0] n5459;
  wire n5461;
  wire [31:0] n5462;
  wire n5464;
  wire [31:0] n5466;
  wire [31:0] n5468;
  wire [31:0] n5470;
  wire [31:0] n5472;
  wire [31:0] n5474;
  wire [30:0] n5475;
  wire [31:0] n5477;
  wire [30:0] n5479;
  wire [31:0] n5485;
  wire n5487;
  wire [31:0] n5488;
  wire n5490;
  wire [31:0] n5492;
  wire [31:0] n5494;
  wire [31:0] n5496;
  wire [31:0] n5498;
  wire [30:0] n5500;
  wire [31:0] n5502;
  wire [31:0] n5503;
  wire [31:0] n5504;
  wire [31:0] n5506;
  wire [31:0] n5508;
  wire [31:0] n5509;
  wire [31:0] n5510;
  wire [31:0] n5512;
  wire [31:0] n5514;
  wire [19:0] n5515;
  wire [30:0] n5516;
  wire n5518;
  wire [19:0] n5519;
  wire [19:0] n5521;
  wire [19:0] n5522;
  wire [19:0] n5524;
  wire [19:0] n5525;
  wire n5526;
  wire [5:0] n5530;
  wire [5:0] n5531;
  wire n5532;
  wire [5:0] n5533;
  wire [5:0] n5535;
  wire [5:0] n5536;
  wire [5:0] n5537;
  wire [20:0] n5538;
  wire [5:0] n5539;
  wire [5:0] n5540;
  wire [20:0] n5541;
  wire [20:0] n5542;
  wire n5543;
  wire n5545;
  wire [20:0] n5546;
  wire [20:0] n5547;
  wire n5548;
  wire [5:0] n5550;
  wire [5:0] n5551;
  wire n5552;
  wire [5:0] n5553;
  wire [5:0] n5554;
  wire [5:0] n5556;
  wire [5:0] n5557;
  wire [5:0] n5558;
  wire [5:0] n5559;
  wire [19:0] n5560;
  wire [19:0] n5561;
  wire n5562;
  wire n5563;
  wire [3:0] n5564;
  wire [3:0] n5565;
  wire n5566;
  wire [263:0] n5567;
  wire [69:0] n5568;
  wire [218:0] n5569;
  wire [218:0] n5570;
  wire [218:0] n5571;
  wire [3:0] n5572;
  wire [3:0] n5573;
  wire [40:0] n5574;
  wire n5575;
  wire [40:0] n5576;
  wire [40:0] n5577;
  wire [36:0] n5578;
  wire [69:0] n5579;
  wire [69:0] n5580;
  wire [31:0] n5596;
  wire [31:0] n5598;
  wire [31:0] n5600;
  wire [31:0] n5602;
  wire [7:0] n5604;
  wire [7:0] n5606;
  wire n5608;
  wire n5610;
  wire [31:0] n5612;
  wire [263:0] n5637;
  wire [263:0] n5638;
  wire [263:0] n5639;
  wire [36:0] n5640;
  wire [69:0] n5641;
  wire [69:0] n5642;
  wire [31:0] n5659;
  wire [31:0] n5662;
  wire [31:0] n5665;
  wire [31:0] n5668;
  wire [7:0] n5671;
  wire [7:0] n5674;
  wire n5677;
  wire n5680;
  wire [31:0] n5683;
  wire [31:0] n5713;
  wire [2:0] n5714;
  wire [2:0] n5716;
  wire [31:0] n5717;
  wire [31:0] n5718;
  wire [2:0] n5719;
  wire [2:0] n5720;
  wire [31:0] n5722;
  wire [2:0] n5723;
  wire [63:0] n5724;
  wire [499:0] n5725;
  wire [2:0] n5726;
  wire [30:0] n5727;
  wire n5729;
  wire n5730;
  wire [499:0] n5731;
  wire [2:0] n5732;
  wire n5734;
  wire n5736;
  wire [63:0] n5738;
  wire [499:0] n5740;
  wire [2:0] n5741;
  wire [2:0] n5743;
  wire [63:0] n5744;
  wire [63:0] n5745;
  wire [2:0] n5746;
  wire [2:0] n5747;
  wire [30:0] n5748;
  wire n5750;
  wire n5751;
  wire [31:0] n5752;
  wire [2:0] n5753;
  wire [2:0] n5755;
  wire [31:0] n5756;
  wire [31:0] n5757;
  wire [2:0] n5758;
  wire [31:0] n5759;
  wire [499:0] n5760;
  wire [2:0] n5761;
  wire n5763;
  wire n5765;
  wire [63:0] n5767;
  wire [499:0] n5769;
  wire [2:0] n5770;
  wire [2:0] n5772;
  wire [63:0] n5773;
  wire [63:0] n5774;
  wire [2:0] n5775;
  localparam [499:0] n5776 = 500'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  wire [63:0] n5778;
  wire [359:0] n5780;
  wire [2:0] n5781;
  wire [63:0] n5784;
  wire [2:0] n5785;
  wire [499:0] n5786;
  wire [499:0] n5787;
  wire [499:0] n5788;
  wire n5798;
  reg [499:0] n5804;
  wire n5805;
  wire n5806;
  wire n5807;
  wire n5808;
  wire n5809;
  wire n5810;
  wire n5811;
  wire n5812;
  wire n5813;
  wire n5814;
  wire n5815;
  wire n5816;
  wire n5817;
  wire n5818;
  wire n5819;
  wire n5820;
  wire n5821;
  wire n5822;
  wire n5823;
  wire n5824;
  wire n5825;
  wire [3:0] n5826;
  wire [31:0] n5827;
  wire [4:0] n5829;
  wire [31:0] n5830;
  wire [31:0] n5831;
  wire [31:0] n5832;
  wire [4:0] n5834;
  wire [31:0] n5835;
  wire [31:0] n5836;
  wire [31:0] n5837;
  wire [4:0] n5839;
  wire [31:0] n5840;
  wire [31:0] n5841;
  wire n5842;
  wire n5843;
  wire n5844;
  wire n5845;
  wire n5846;
  wire n5847;
  wire n5848;
  wire n5849;
  wire n5850;
  wire n5851;
  wire n5852;
  wire n5853;
  wire n5854;
  wire n5855;
  wire n5856;
  wire n5857;
  wire n5858;
  wire n5859;
  wire n5860;
  wire n5861;
  wire n5862;
  wire n5863;
  wire n5864;
  wire n5865;
  wire n5866;
  wire n5867;
  wire n5868;
  wire n5869;
  wire n5870;
  wire n5871;
  wire n5872;
  wire n5873;
  wire n5874;
  wire n5875;
  wire n5876;
  wire n5877;
  wire n5878;
  wire n5879;
  wire [7:0] n5880;
  wire n5881;
  wire n5882;
  wire n5883;
  wire n5884;
  wire n5885;
  wire n5886;
  wire n5887;
  wire n5888;
  wire n5889;
  wire n5890;
  wire n5891;
  wire n5892;
  wire n5893;
  wire n5894;
  wire n5895;
  wire n5896;
  wire n5897;
  wire n5898;
  wire n5899;
  wire n5900;
  wire n5901;
  wire n5902;
  wire n5903;
  wire n5904;
  wire n5905;
  wire n5906;
  wire n5907;
  wire n5908;
  wire n5909;
  wire n5910;
  wire n5911;
  wire n5912;
  wire n5913;
  wire n5914;
  wire [7:0] n5915;
  wire n5916;
  wire n5917;
  wire n5918;
  wire n5919;
  wire n5920;
  wire n5921;
  wire n5922;
  wire n5923;
  wire n5924;
  wire n5925;
  wire n5926;
  wire n5927;
  wire n5928;
  wire n5929;
  wire n5930;
  wire n5931;
  wire n5932;
  wire n5933;
  wire n5934;
  wire n5935;
  wire n5936;
  wire n5937;
  wire n5938;
  wire n5939;
  wire n5940;
  wire n5941;
  wire n5942;
  wire n5943;
  wire n5944;
  wire n5945;
  wire n5946;
  wire n5947;
  wire n5948;
  wire n5949;
  wire [7:0] n5950;
  wire n5951;
  wire [31:0] n5952;
  wire [4:0] n5954;
  wire [31:0] n5955;
  wire [31:0] n5956;
  wire [31:0] n5957;
  wire [4:0] n5959;
  wire [31:0] n5960;
  wire [31:0] n5961;
  wire [31:0] n5962;
  wire [4:0] n5964;
  wire [31:0] n5965;
  wire [31:0] n5966;
  wire [31:0] n5967;
  wire [4:0] n5969;
  wire [31:0] n5970;
  wire [31:0] n5971;
  wire [31:0] n5972;
  wire [4:0] n5974;
  wire [31:0] n5975;
  wire [31:0] n5976;
  wire n5977;
  wire n5978;
  wire [31:0] n5979;
  wire [31:0] n5980;
  wire [31:0] n5981;
  wire [31:0] n5982;
  wire [63:0] n5983;
  wire n5984;
  wire n5985;
  wire [31:0] n5986;
  wire [31:0] n5987;
  wire [31:0] n5988;
  wire [31:0] n5989;
  wire [63:0] n5990;
  assign pc_out = n3630; //(module output)
  assign out_mask = n5659; //(module output)
  assign out_val = n5662; //(module output)
  assign dir_mask = n5665; //(module output)
  assign dir_val = n5668; //(module output)
  assign irq_set = n5671; //(module output)
  assign irq_clr = n5674; //(module output)
  assign tx_level = n3633; //(module output)
  assign rx_data = n3635; //(module output)
  assign rx_level = n3634; //(module output)
  assign pc_dbg = n3631; //(module output)
  assign f_dbg = n3632; //(module output)
  /*# engine.vhdl:11:8 */
  assign n3617 = {\cfg[pll_i] , \cfg[pll_p] , \cfg[pll_on] , \cfg[lc_stuff] , \cfg[lc_ones] , \cfg[lc_diff] , \cfg[lc_nrzi] , \cfg[lc_in] , \cfg[lc_out] , \cfg[lc_msb] , \cfg[lc_poly] , \cfg[nco_inc] , \cfg[pull_thresh] , \cfg[push_thresh] , \cfg[wrap_bottom] , \cfg[wrap_top] , \cfg[pair] , \cfg[out_right] , \cfg[in_right] , \cfg[side_opt] , \cfg[side_n] , \cfg[set_count] , \cfg[out_count] , \cfg[jmp_pin] , \cfg[side_base] , \cfg[set_base] , \cfg[out_base] , \cfg[in_base] };
  /*# engine.vhdl:80:12 */
  assign r = n5804; // (signal)
  /*# engine.vhdl:80:15 */
  assign rin = n5788; // (signal)
  /*# engine.vhdl:106:17 */
  assign n3630 = r[5:0]; // extract
  /*# engine.vhdl:107:17 */
  assign n3631 = r[5:0]; // extract
  /*# engine.vhdl:108:17 */
  assign n3632 = r[218]; // extract
  /*# engine.vhdl:109:19 */
  assign n3633 = r[496:494]; // extract
  /*# engine.vhdl:110:19 */
  assign n3634 = r[499:497]; // extract
  /*# engine.vhdl:111:21 */
  assign n3635 = r[493:462]; // extract
  /*# engine.vhdl:257:32 */
  assign n3690 = r[260:256]; // extract
  /*# engine.vhdl:258:20 */
  assign n3692 = r[261:256]; // extract
  /*# engine.vhdl:258:26 */
  assign n3693 = {25'b0, n3692};  // uext
  /*# engine.vhdl:258:26 */
  assign n3695 = $unsigned(n3693) < $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:258:42 */
  assign n3700 = n5805 != n5806;
  /*# engine.vhdl:258:31 */
  assign n3701 = n3700 & n3695;
  /*# engine.vhdl:259:43 */
  assign n3704 = r[262]; // extract
  /*# engine.vhdl:259:33 */
  assign n3705 = n3704 & n5807;
  /*# engine.vhdl:259:65 */
  assign n3708 = ~n5808;
  /*# engine.vhdl:259:81 */
  assign n3709 = r[263]; // extract
  /*# engine.vhdl:259:71 */
  assign n3710 = n3709 & n3708;
  /*# engine.vhdl:259:54 */
  assign n3711 = n3705 | n3710;
  /*# engine.vhdl:258:53 */
  assign n3712 = n3711 & n3701;
  /*# engine.vhdl:260:21 */
  assign n3713 = r[296]; // extract
  /*# engine.vhdl:261:21 */
  assign n3714 = r[295:264]; // extract
  /*# engine.vhdl:262:31 */
  assign n3715 = r[296]; // extract
  /*# engine.vhdl:262:40 */
  assign n3716 = ~n3715;
  /*# engine.vhdl:262:25 */
  assign n3717 = n3716 & enable;
  /*# engine.vhdl:262:46 */
  assign n3718 = n3712 & n3717;
  /*# engine.vhdl:264:28 */
  assign n3720 = tb24 - 32'b00000000000000000000000100000000;
  /*# engine.vhdl:262:9 */
  assign n3722 = n3718 ? 1'b1 : n3713;
  /*# engine.vhdl:262:9 */
  assign n3723 = n3718 ? n3720 : n3714;
  /*# engine.vhdl:114:18 */
  assign n3724 = r[499:297]; // extract
  /*# engine.vhdl:272:16 */
  assign n3727 = n3617[95:64]; // extract
  /*# engine.vhdl:272:24 */
  assign n3729 = n3727 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:272:29 */
  assign n3730 = enable & n3729;
  /*# engine.vhdl:273:31 */
  assign n3731 = r[255:224]; // extract
  /*# engine.vhdl:273:27 */
  assign n3733 = {1'b0, n3731};
  /*# engine.vhdl:273:50 */
  assign n3734 = n3617[95:64]; // extract
  /*# engine.vhdl:273:62 */
  assign n3735 = r[328:297]; // extract
  /*# engine.vhdl:273:58 */
  assign n3736 = n3734 + n3735;
  /*# engine.vhdl:273:43 */
  assign n3738 = {1'b0, n3736};
  /*# engine.vhdl:273:36 */
  assign n3739 = n3733 + n3738;
  /*# engine.vhdl:274:27 */
  assign n3740 = n3739[32]; // extract
  /*# engine.vhdl:275:27 */
  assign n3741 = n3739[31:0]; // extract
  /*# engine.vhdl:276:20 */
  assign n3742 = n3617[137]; // extract
  /*# engine.vhdl:276:33 */
  assign n3743 = n3712 & n3742;
  /*# engine.vhdl:114:18 */
  assign n3744 = r[223:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n3745 = r[263:256]; // extract
  /*# engine.vhdl:114:18 */
  assign n3746 = {n3724, n3722, n3723, n3745, n3741, n3744};
  /*# engine.vhdl:279:35 */
  assign n3747 = n3746[255:224]; // extract
  /*# engine.vhdl:279:39 */
  assign n3749 = n3747 ^ 32'b10000000000000000000000000000000;
  /*# engine.vhdl:114:18 */
  assign n3750 = r[223:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n3751 = r[263:256]; // extract
  /*# engine.vhdl:114:18 */
  assign n3752 = {n3724, n3722, n3723, n3751, n3741, n3750};
  /*# engine.vhdl:280:28 */
  assign n3753 = n3752[255:224]; // extract
  /*# engine.vhdl:280:75 */
  assign n3754 = n3617[141:138]; // extract
  /*# engine.vhdl:280:60 */
  assign n3755 = {27'b0, n3754};  // uext
  /*# engine.vhdl:280:43 */
  assign n3756 = $signed(n3749) >>> n3755;
  /*# engine.vhdl:280:32 */
  assign n3757 = n3753 - n3756;
  /*# engine.vhdl:281:24 */
  assign n3758 = n3617[145:142]; // extract
  /*# engine.vhdl:281:30 */
  assign n3759 = {27'b0, n3758};  // uext
  /*# engine.vhdl:281:30 */
  assign n3761 = n3759 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:282:32 */
  assign n3762 = r[328:297]; // extract
  /*# engine.vhdl:282:79 */
  assign n3763 = n3617[145:142]; // extract
  /*# engine.vhdl:282:64 */
  assign n3764 = {27'b0, n3763};  // uext
  /*# engine.vhdl:282:47 */
  assign n3765 = $signed(n3749) >>> n3764;
  /*# engine.vhdl:282:36 */
  assign n3766 = n3762 - n3765;
  /*# engine.vhdl:114:18 */
  assign n3767 = r[328:297]; // extract
  /*# engine.vhdl:272:9 */
  assign n3768 = n3776 ? n3766 : n3767;
  /*# engine.vhdl:276:13 */
  assign n3769 = n3743 ? n3757 : n3741;
  /*# engine.vhdl:276:13 */
  assign n3771 = n3761 & n3743;
  /*# engine.vhdl:114:18 */
  assign n3773 = r[255:224]; // extract
  /*# engine.vhdl:272:9 */
  assign n3774 = n3730 ? n3769 : n3773;
  /*# engine.vhdl:272:9 */
  assign n3776 = n3771 & n3730;
  /*# engine.vhdl:114:18 */
  assign n3777 = r[263:256]; // extract
  /*# engine.vhdl:114:18 */
  assign n3778 = r[223:0]; // extract
  /*# engine.vhdl:272:9 */
  assign n3781 = n3730 ? n3740 : 1'b0;
  /*# engine.vhdl:287:41 */
  assign n3785 = instr[15:13]; // extract
  /*# engine.vhdl:288:30 */
  assign n3787 = instr[12:9]; // extract
  /*# engine.vhdl:292:18 */
  assign n3789 = r[222:219]; // extract
  /*# engine.vhdl:292:24 */
  assign n3790 = {27'b0, n3789};  // uext
  /*# engine.vhdl:292:24 */
  assign n3792 = n3790 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:293:30 */
  assign n3793 = r[222:219]; // extract
  /*# engine.vhdl:293:36 */
  assign n3795 = n3793 - 4'b0001;
  /*# engine.vhdl:296:43 */
  assign n3796 = n3617[35:34]; // extract
  /*# engine.vhdl:296:17 */
  assign n3798 = {1'b0, n3796};  // uext
  /*# engine.vhdl:297:24 */
  assign n3799 = n3617[36]; // extract
  /*# engine.vhdl:298:40 */
  assign n3800 = {29'b0, n3798};  // uext
  /*# engine.vhdl:298:40 */
  assign n3802 = n3800 + 32'b00000000000000000000000000000001;
  /*# engine.vhdl:298:21 */
  assign n3803 = n3802[2:0];  // trunc
  /*# engine.vhdl:297:17 */
  assign n3804 = n3799 ? n3803 : n3798;
  /*# engine.vhdl:300:66 */
  assign n3805 = {28'b0, n3804};  // uext
  /*# engine.vhdl:300:34 */
  assign n3807 = 4'b1111 >> n3805;
  /*# engine.vhdl:300:30 */
  assign n3808 = n3787 & n3807;
  /*# engine.vhdl:301:45 */
  assign n3809 = {29'b0, n3804};  // uext
  /*# engine.vhdl:301:45 */
  assign n3811 = 32'b00000000000000000000000000000100 - n3809;
  /*# engine.vhdl:301:43 */
  assign n3812 = n3811[30:0];  // trunc
  /*# engine.vhdl:301:28 */
  assign n3813 = n3787 >> n3812;
  /*# engine.vhdl:302:36 */
  assign n3814 = {29'b0, n3804};  // uext
  /*# engine.vhdl:302:36 */
  assign n3816 = n3814 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:303:24 */
  assign n3817 = n3617[36]; // extract
  /*# engine.vhdl:303:51 */
  assign n3818 = {29'b0, n3804};  // uext
  /*# engine.vhdl:303:51 */
  assign n3820 = n3818 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:303:39 */
  assign n3821 = n3820 & n3817;
  /*# engine.vhdl:304:54 */
  assign n3822 = n3617[35:34]; // extract
  /*# engine.vhdl:305:43 */
  assign n3826 = n3617[35:34]; // extract
  /*# engine.vhdl:303:17 */
  assign n3831 = n3821 ? n5809 : n3816;
  /*# engine.vhdl:303:17 */
  assign n3832 = n3821 ? n5826 : n3813;
  /*# engine.vhdl:307:36 */
  assign n3833 = n3617[35:34]; // extract
  /*# engine.vhdl:307:43 */
  assign n3834 = {29'b0, n3833};  // uext
  /*# engine.vhdl:307:43 */
  assign n3836 = n3834 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:307:28 */
  assign n3837 = n3836 & n3831;
  /*# engine.vhdl:308:37 */
  assign n3839 = n3617[19:15]; // extract
  /*# engine.vhdl:308:63 */
  assign n3840 = n3617[35:34]; // extract
  /*# engine.vhdl:308:48 */
  assign n3841 = {29'b0, n3840};  // uext
  /*# engine.vhdl:95:18 */
  assign n3848 = {1'b0, n3841};  // uext
  /*# engine.vhdl:95:18 */
  assign n3850 = $signed(n3848) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n3851 = {1'b0, n3841};  // uext
  /*# engine.vhdl:97:21 */
  assign n3853 = $signed(n3851) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n3855 = 32'b00000000000000000000000000000001 << n3841;
  /*# engine.vhdl:98:56 */
  assign n3857 = n3855 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n3859 = n3853 ? n3857 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n3861 = n3850 ? 32'b11111111111111111111111111111111 : n3859;
  /*# engine.vhdl:101:35 */
  assign n3863 = {26'b0, n3839};  // uext
  /*# engine.vhdl:309:37 */
  assign n3866 = n3617[19:15]; // extract
  /*# engine.vhdl:309:63 */
  assign n3867 = n3617[35:34]; // extract
  /*# engine.vhdl:309:48 */
  assign n3868 = {29'b0, n3867};  // uext
  /*# engine.vhdl:309:72 */
  assign n3869 = {28'b0, n3832};  // uext
  /*# engine.vhdl:95:18 */
  assign n3875 = {1'b0, n3868};  // uext
  /*# engine.vhdl:95:18 */
  assign n3877 = $signed(n3875) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n3878 = {1'b0, n3868};  // uext
  /*# engine.vhdl:97:21 */
  assign n3880 = $signed(n3878) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n3882 = 32'b00000000000000000000000000000001 << n3868;
  /*# engine.vhdl:98:56 */
  assign n3884 = n3882 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n3886 = n3880 ? n3884 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n3888 = n3877 ? 32'b11111111111111111111111111111111 : n3886;
  /*# engine.vhdl:103:30 */
  assign n3890 = n3869 & n3888;
  /*# engine.vhdl:103:37 */
  assign n3891 = {26'b0, n3866};  // uext
  /*# engine.vhdl:307:17 */
  assign n3894 = n3837 ? n5831 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:307:17 */
  assign n3896 = n3837 ? n5836 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:312:59 */
  assign n3897 = n3617[4:0]; // extract
  /*# engine.vhdl:312:44 */
  assign n3898 = {26'b0, n3897};  // uext
  /*# engine.vhdl:317:38 */
  assign n3900 = instr[4:0]; // extract
  /*# engine.vhdl:317:51 */
  assign n3901 = {26'b0, n3900};  // uext
  /*# engine.vhdl:317:51 */
  assign n3903 = n3901 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:317:30 */
  assign n3905 = n3903 ? 6'b100000 : n3908;
  /*# engine.vhdl:317:74 */
  assign n3906 = instr[4:0]; // extract
  /*# engine.vhdl:317:55 */
  assign n3908 = {1'b0, n3906};  // uext
  /*# engine.vhdl:318:52 */
  assign n3909 = {26'b0, n3905};  // uext
  /*# engine.vhdl:318:52 */
  assign n3911 = n3909 == 32'b00000000000000000000000000100000;
  /*# engine.vhdl:318:43 */
  assign n3913 = n3911 ? 32'b11111111111111111111111111111111 : n3918;
  /*# engine.vhdl:318:93 */
  assign n3914 = {25'b0, n3905};  // uext
  /*# engine.vhdl:318:62 */
  assign n3916 = 32'b00000000000000000000000000000001 << n3914;
  /*# engine.vhdl:318:98 */
  assign n3918 = n3916 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:319:49 */
  assign n3920 = instr[8:6]; // extract
  /*# engine.vhdl:319:35 */
  assign n3921 = {28'b0, n3920};  // uext
  /*# engine.vhdl:319:71 */
  assign n3922 = r[37:6]; // extract
  /*# engine.vhdl:319:76 */
  assign n3923 = r[69:38]; // extract
  /*# engine.vhdl:319:87 */
  assign n3924 = r[101:70]; // extract
  /*# engine.vhdl:319:94 */
  assign n3925 = r[133:102]; // extract
  /*# engine.vhdl:236:17 */
  assign n3931 = n3921 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:237:17 */
  assign n3933 = n3921 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:238:17 */
  assign n3935 = n3921 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:239:17 */
  assign n3938 = n3921 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:240:17 */
  assign n3940 = n3921 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:241:17 */
  assign n3942 = n3921 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:242:17 */
  assign n3944 = n3921 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:235:13 */
  assign n3945 = {n3944, n3942, n3940, n3938, n3935, n3933, n3931};
  /*# engine.vhdl:235:13 */
  always @*
    case (n3945)
      7'b1000000: n3946 = n3924;
      7'b0100000: n3946 = tb24;
      7'b0010000: n3946 = n3723;
      7'b0001000: n3946 = 32'b00000000000000000000000000000000;
      7'b0000100: n3946 = n3923;
      7'b0000010: n3946 = n3922;
      7'b0000001: n3946 = n5841;
      default: n3946 = n3925;
    endcase
  /*# engine.vhdl:320:32 */
  assign n3947 = {29'b0, n3785};  // uext
  /*# engine.vhdl:320:32 */
  assign n3949 = n3947 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:320:43 */
  assign n3950 = instr[8:6]; // extract
  /*# engine.vhdl:320:56 */
  assign n3951 = {28'b0, n3950};  // uext
  /*# engine.vhdl:320:56 */
  assign n3953 = n3951 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:320:36 */
  assign n3954 = n3953 & n3949;
  /*# engine.vhdl:320:67 */
  assign n3955 = instr[4:0]; // extract
  /*# engine.vhdl:320:80 */
  assign n3956 = {26'b0, n3955};  // uext
  /*# engine.vhdl:320:80 */
  assign n3958 = n3956 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:320:60 */
  assign n3959 = n3958 & n3954;
  /*# engine.vhdl:320:92 */
  assign n3960 = n3617[130]; // extract
  /*# engine.vhdl:320:84 */
  assign n3961 = n3960 & n3959;
  /*# engine.vhdl:323:32 */
  assign n3963 = n5841[0]; // extract
  /*# engine.vhdl:227:20 */
  assign n3967 = n3617[131]; // extract
  /*# engine.vhdl:228:36 */
  assign n3968 = r[365]; // extract
  /*# engine.vhdl:228:30 */
  assign n3969 = n3963 ^ n3968;
  /*# engine.vhdl:228:23 */
  assign n3970 = ~n3969;
  /*# engine.vhdl:227:13 */
  assign n3971 = n3967 ? n3970 : n3963;
  /*# engine.vhdl:114:18 */
  assign n3972 = r[365]; // extract
  /*# engine.vhdl:322:17 */
  assign n3973 = n3961 ? n3963 : n3972;
  /*# engine.vhdl:145:18 */
  assign n3974 = n3946[0]; // extract
  /*# engine.vhdl:322:17 */
  assign n3975 = n3961 ? n3971 : n3974;
  /*# engine.vhdl:145:18 */
  assign n3976 = n3946[31:1]; // extract
  /*# engine.vhdl:322:17 */
  assign n3978 = n3961 ? n3971 : 1'b0;
  /*# engine.vhdl:326:48 */
  assign n3980 = {29'b0, n3785};  // uext
  /*# engine.vhdl:326:48 */
  assign n3982 = n3980 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:326:31 */
  assign n3983 = n3617[37]; // extract
  /*# engine.vhdl:326:40 */
  assign n3984 = n3982 ? n3983 : n3985;
  /*# engine.vhdl:326:61 */
  assign n3985 = n3617[38]; // extract
  /*# engine.vhdl:327:41 */
  assign n3986 = {29'b0, n3785};  // uext
  /*# engine.vhdl:327:41 */
  assign n3988 = n3986 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:327:29 */
  assign n3989 = r[101:70]; // extract
  /*# engine.vhdl:327:33 */
  assign n3990 = n3988 ? n3989 : n3991;
  /*# engine.vhdl:327:52 */
  assign n3991 = r[133:102]; // extract
  /*# engine.vhdl:86:22 */
  assign n3998 = n3990[31]; // extract
  /*# engine.vhdl:86:22 */
  assign n4001 = n3990[30]; // extract
  /*# engine.vhdl:86:22 */
  assign n4003 = n3990[29]; // extract
  /*# engine.vhdl:86:22 */
  assign n4005 = n3990[28]; // extract
  /*# engine.vhdl:86:22 */
  assign n4007 = n3990[27]; // extract
  /*# engine.vhdl:86:22 */
  assign n4009 = n3990[26]; // extract
  /*# engine.vhdl:86:22 */
  assign n4011 = n3990[25]; // extract
  /*# engine.vhdl:86:22 */
  assign n4013 = n3990[24]; // extract
  /*# engine.vhdl:86:22 */
  assign n4015 = n3990[23]; // extract
  /*# engine.vhdl:86:22 */
  assign n4017 = n3990[22]; // extract
  /*# engine.vhdl:86:22 */
  assign n4019 = n3990[21]; // extract
  /*# engine.vhdl:86:22 */
  assign n4021 = n3990[20]; // extract
  /*# engine.vhdl:86:22 */
  assign n4023 = n3990[19]; // extract
  /*# engine.vhdl:86:22 */
  assign n4025 = n3990[18]; // extract
  /*# engine.vhdl:86:22 */
  assign n4027 = n3990[17]; // extract
  /*# engine.vhdl:86:22 */
  assign n4029 = n3990[16]; // extract
  /*# engine.vhdl:86:22 */
  assign n4031 = n3990[15]; // extract
  /*# engine.vhdl:86:22 */
  assign n4033 = n3990[14]; // extract
  /*# engine.vhdl:86:22 */
  assign n4035 = n3990[13]; // extract
  /*# engine.vhdl:86:22 */
  assign n4037 = n3990[12]; // extract
  /*# engine.vhdl:86:22 */
  assign n4039 = n3990[11]; // extract
  /*# engine.vhdl:86:22 */
  assign n4041 = n3990[10]; // extract
  /*# engine.vhdl:86:22 */
  assign n4043 = n3990[9]; // extract
  /*# engine.vhdl:86:22 */
  assign n4045 = n3990[8]; // extract
  /*# engine.vhdl:86:22 */
  assign n4047 = n3990[7]; // extract
  /*# engine.vhdl:86:22 */
  assign n4049 = n3990[6]; // extract
  /*# engine.vhdl:86:22 */
  assign n4051 = n3990[5]; // extract
  /*# engine.vhdl:86:22 */
  assign n4053 = n3990[4]; // extract
  /*# engine.vhdl:86:22 */
  assign n4055 = n3990[3]; // extract
  /*# engine.vhdl:86:22 */
  assign n4057 = n3990[2]; // extract
  /*# engine.vhdl:86:22 */
  assign n4059 = n3990[1]; // extract
  /*# engine.vhdl:86:22 */
  assign n4061 = n3990[0]; // extract
  /*# engine.vhdl:83:18 */
  assign n4062 = {n4061, n4059, n4057, n4055, n4053, n4051, n4049, n4047, n4045, n4043, n4041, n4039, n4037, n4035, n4033, n4031, n4029, n4027, n4025, n4023, n4021, n4019, n4017, n4015, n4013, n4011, n4009, n4007, n4005, n4003, n4001, n3998};
  /*# engine.vhdl:328:37 */
  assign n4063 = n3984 ? n4062 : n3990;
  /*# engine.vhdl:329:44 */
  assign n4064 = {25'b0, n3905};  // uext
  /*# engine.vhdl:329:27 */
  assign n4065 = n4063 << n4064;
  /*# engine.vhdl:86:22 */
  assign n4072 = n4065[31]; // extract
  /*# engine.vhdl:86:22 */
  assign n4075 = n4065[30]; // extract
  /*# engine.vhdl:86:22 */
  assign n4077 = n4065[29]; // extract
  /*# engine.vhdl:86:22 */
  assign n4079 = n4065[28]; // extract
  /*# engine.vhdl:86:22 */
  assign n4081 = n4065[27]; // extract
  /*# engine.vhdl:86:22 */
  assign n4083 = n4065[26]; // extract
  /*# engine.vhdl:86:22 */
  assign n4085 = n4065[25]; // extract
  /*# engine.vhdl:86:22 */
  assign n4087 = n4065[24]; // extract
  /*# engine.vhdl:86:22 */
  assign n4089 = n4065[23]; // extract
  /*# engine.vhdl:86:22 */
  assign n4091 = n4065[22]; // extract
  /*# engine.vhdl:86:22 */
  assign n4093 = n4065[21]; // extract
  /*# engine.vhdl:86:22 */
  assign n4095 = n4065[20]; // extract
  /*# engine.vhdl:86:22 */
  assign n4097 = n4065[19]; // extract
  /*# engine.vhdl:86:22 */
  assign n4099 = n4065[18]; // extract
  /*# engine.vhdl:86:22 */
  assign n4101 = n4065[17]; // extract
  /*# engine.vhdl:86:22 */
  assign n4103 = n4065[16]; // extract
  /*# engine.vhdl:86:22 */
  assign n4105 = n4065[15]; // extract
  /*# engine.vhdl:86:22 */
  assign n4107 = n4065[14]; // extract
  /*# engine.vhdl:86:22 */
  assign n4109 = n4065[13]; // extract
  /*# engine.vhdl:86:22 */
  assign n4111 = n4065[12]; // extract
  /*# engine.vhdl:86:22 */
  assign n4113 = n4065[11]; // extract
  /*# engine.vhdl:86:22 */
  assign n4115 = n4065[10]; // extract
  /*# engine.vhdl:86:22 */
  assign n4117 = n4065[9]; // extract
  /*# engine.vhdl:86:22 */
  assign n4119 = n4065[8]; // extract
  /*# engine.vhdl:86:22 */
  assign n4121 = n4065[7]; // extract
  /*# engine.vhdl:86:22 */
  assign n4123 = n4065[6]; // extract
  /*# engine.vhdl:86:22 */
  assign n4125 = n4065[5]; // extract
  /*# engine.vhdl:86:22 */
  assign n4127 = n4065[4]; // extract
  /*# engine.vhdl:86:22 */
  assign n4129 = n4065[3]; // extract
  /*# engine.vhdl:86:22 */
  assign n4131 = n4065[2]; // extract
  /*# engine.vhdl:86:22 */
  assign n4133 = n4065[1]; // extract
  /*# engine.vhdl:86:22 */
  assign n4135 = n4065[0]; // extract
  /*# engine.vhdl:83:18 */
  assign n4136 = {n4135, n4133, n4131, n4129, n4127, n4125, n4123, n4121, n4119, n4117, n4115, n4113, n4111, n4109, n4107, n4105, n4103, n4101, n4099, n4097, n4095, n4093, n4091, n4089, n4087, n4085, n4083, n4081, n4079, n4077, n4075, n4072};
  /*# engine.vhdl:330:37 */
  assign n4137 = n3984 ? n4136 : n4065;
  /*# engine.vhdl:331:52 */
  assign n4138 = {29'b0, n3785};  // uext
  /*# engine.vhdl:331:52 */
  assign n4140 = n4138 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:145:18 */
  assign n4141 = {n3976, n3975};
  /*# engine.vhdl:331:35 */
  assign n4142 = n4141 & n3913;
  /*# engine.vhdl:331:44 */
  assign n4143 = n4140 ? n4142 : n4215;
  /*# engine.vhdl:86:22 */
  assign n4151 = r[133]; // extract
  /*# engine.vhdl:86:22 */
  assign n4154 = r[132]; // extract
  /*# engine.vhdl:86:22 */
  assign n4156 = r[131]; // extract
  /*# engine.vhdl:86:22 */
  assign n4158 = r[130]; // extract
  /*# engine.vhdl:86:22 */
  assign n4160 = r[129]; // extract
  /*# engine.vhdl:86:22 */
  assign n4162 = r[128]; // extract
  /*# engine.vhdl:86:22 */
  assign n4164 = r[127]; // extract
  /*# engine.vhdl:86:22 */
  assign n4166 = r[126]; // extract
  /*# engine.vhdl:86:22 */
  assign n4168 = r[125]; // extract
  /*# engine.vhdl:86:22 */
  assign n4170 = r[124]; // extract
  /*# engine.vhdl:86:22 */
  assign n4172 = r[123]; // extract
  /*# engine.vhdl:86:22 */
  assign n4174 = r[122]; // extract
  /*# engine.vhdl:86:22 */
  assign n4176 = r[121]; // extract
  /*# engine.vhdl:86:22 */
  assign n4178 = r[120]; // extract
  /*# engine.vhdl:86:22 */
  assign n4180 = r[119]; // extract
  /*# engine.vhdl:86:22 */
  assign n4182 = r[118]; // extract
  /*# engine.vhdl:86:22 */
  assign n4184 = r[117]; // extract
  /*# engine.vhdl:86:22 */
  assign n4186 = r[116]; // extract
  /*# engine.vhdl:86:22 */
  assign n4188 = r[115]; // extract
  /*# engine.vhdl:86:22 */
  assign n4190 = r[114]; // extract
  /*# engine.vhdl:86:22 */
  assign n4192 = r[113]; // extract
  /*# engine.vhdl:86:22 */
  assign n4194 = r[112]; // extract
  /*# engine.vhdl:86:22 */
  assign n4196 = r[111]; // extract
  /*# engine.vhdl:86:22 */
  assign n4198 = r[110]; // extract
  /*# engine.vhdl:86:22 */
  assign n4200 = r[109]; // extract
  /*# engine.vhdl:86:22 */
  assign n4202 = r[108]; // extract
  /*# engine.vhdl:86:22 */
  assign n4204 = r[107]; // extract
  /*# engine.vhdl:86:22 */
  assign n4206 = r[106]; // extract
  /*# engine.vhdl:86:22 */
  assign n4208 = r[105]; // extract
  /*# engine.vhdl:86:22 */
  assign n4210 = r[104]; // extract
  /*# engine.vhdl:86:22 */
  assign n4212 = r[103]; // extract
  /*# engine.vhdl:86:22 */
  assign n4214 = r[102]; // extract
  /*# engine.vhdl:83:18 */
  assign n4215 = {n4214, n4212, n4210, n4208, n4206, n4204, n4202, n4200, n4198, n4196, n4194, n4192, n4190, n4188, n4186, n4184, n4182, n4180, n4178, n4176, n4174, n4172, n4170, n4168, n4166, n4164, n4162, n4160, n4158, n4156, n4154, n4151};
  /*# engine.vhdl:332:47 */
  assign n4216 = {26'b0, n3905};  // uext
  /*# engine.vhdl:332:47 */
  assign n4218 = 32'b00000000000000000000000000100000 - n4216;
  /*# engine.vhdl:332:44 */
  assign n4219 = n4218[30:0];  // trunc
  /*# engine.vhdl:332:27 */
  assign n4220 = n4143 << n4219;
  /*# engine.vhdl:333:40 */
  assign n4221 = {29'b0, n3785};  // uext
  /*# engine.vhdl:333:40 */
  assign n4223 = n4221 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:333:32 */
  assign n4224 = n4223 ? n4220 : n4295;
  /*# engine.vhdl:86:22 */
  assign n4231 = n4220[31]; // extract
  /*# engine.vhdl:86:22 */
  assign n4234 = n4220[30]; // extract
  /*# engine.vhdl:86:22 */
  assign n4236 = n4220[29]; // extract
  /*# engine.vhdl:86:22 */
  assign n4238 = n4220[28]; // extract
  /*# engine.vhdl:86:22 */
  assign n4240 = n4220[27]; // extract
  /*# engine.vhdl:86:22 */
  assign n4242 = n4220[26]; // extract
  /*# engine.vhdl:86:22 */
  assign n4244 = n4220[25]; // extract
  /*# engine.vhdl:86:22 */
  assign n4246 = n4220[24]; // extract
  /*# engine.vhdl:86:22 */
  assign n4248 = n4220[23]; // extract
  /*# engine.vhdl:86:22 */
  assign n4250 = n4220[22]; // extract
  /*# engine.vhdl:86:22 */
  assign n4252 = n4220[21]; // extract
  /*# engine.vhdl:86:22 */
  assign n4254 = n4220[20]; // extract
  /*# engine.vhdl:86:22 */
  assign n4256 = n4220[19]; // extract
  /*# engine.vhdl:86:22 */
  assign n4258 = n4220[18]; // extract
  /*# engine.vhdl:86:22 */
  assign n4260 = n4220[17]; // extract
  /*# engine.vhdl:86:22 */
  assign n4262 = n4220[16]; // extract
  /*# engine.vhdl:86:22 */
  assign n4264 = n4220[15]; // extract
  /*# engine.vhdl:86:22 */
  assign n4266 = n4220[14]; // extract
  /*# engine.vhdl:86:22 */
  assign n4268 = n4220[13]; // extract
  /*# engine.vhdl:86:22 */
  assign n4270 = n4220[12]; // extract
  /*# engine.vhdl:86:22 */
  assign n4272 = n4220[11]; // extract
  /*# engine.vhdl:86:22 */
  assign n4274 = n4220[10]; // extract
  /*# engine.vhdl:86:22 */
  assign n4276 = n4220[9]; // extract
  /*# engine.vhdl:86:22 */
  assign n4278 = n4220[8]; // extract
  /*# engine.vhdl:86:22 */
  assign n4280 = n4220[7]; // extract
  /*# engine.vhdl:86:22 */
  assign n4282 = n4220[6]; // extract
  /*# engine.vhdl:86:22 */
  assign n4284 = n4220[5]; // extract
  /*# engine.vhdl:86:22 */
  assign n4286 = n4220[4]; // extract
  /*# engine.vhdl:86:22 */
  assign n4288 = n4220[3]; // extract
  /*# engine.vhdl:86:22 */
  assign n4290 = n4220[2]; // extract
  /*# engine.vhdl:86:22 */
  assign n4292 = n4220[1]; // extract
  /*# engine.vhdl:86:22 */
  assign n4294 = n4220[0]; // extract
  /*# engine.vhdl:83:18 */
  assign n4295 = {n4294, n4292, n4290, n4288, n4286, n4284, n4282, n4280, n4278, n4276, n4274, n4272, n4270, n4268, n4266, n4264, n4262, n4260, n4258, n4256, n4254, n4252, n4250, n4248, n4246, n4244, n4242, n4240, n4238, n4236, n4234, n4231};
  /*# engine.vhdl:337:28 */
  assign n4296 = r[5:0]; // extract
  /*# engine.vhdl:341:35 */
  assign n4297 = instr[5:0]; // extract
  /*# engine.vhdl:342:44 */
  assign n4298 = instr[8:6]; // extract
  /*# engine.vhdl:342:30 */
  assign n4299 = {28'b0, n4298};  // uext
  /*# engine.vhdl:343:29 */
  assign n4301 = n4299 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:344:49 */
  assign n4302 = r[37:6]; // extract
  /*# engine.vhdl:344:51 */
  assign n4304 = n4302 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:344:29 */
  assign n4306 = n4299 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:345:49 */
  assign n4307 = r[37:6]; // extract
  /*# engine.vhdl:345:51 */
  assign n4309 = n4307 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:345:66 */
  assign n4310 = r[37:6]; // extract
  /*# engine.vhdl:345:68 */
  assign n4312 = n4310 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:345:29 */
  assign n4314 = n4299 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:346:49 */
  assign n4315 = r[69:38]; // extract
  /*# engine.vhdl:346:51 */
  assign n4317 = n4315 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:346:29 */
  assign n4319 = n4299 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:347:49 */
  assign n4320 = r[69:38]; // extract
  /*# engine.vhdl:347:51 */
  assign n4322 = n4320 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:347:66 */
  assign n4323 = r[69:38]; // extract
  /*# engine.vhdl:347:68 */
  assign n4325 = n4323 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:347:29 */
  assign n4327 = n4299 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:348:49 */
  assign n4328 = r[37:6]; // extract
  /*# engine.vhdl:348:56 */
  assign n4329 = r[69:38]; // extract
  /*# engine.vhdl:348:51 */
  assign n4330 = n4328 != n4329;
  /*# engine.vhdl:348:29 */
  assign n4332 = n4299 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:349:66 */
  assign n4333 = n3617[24:20]; // extract
  /*# engine.vhdl:349:29 */
  assign n4338 = n4299 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:350:54 */
  assign n4339 = r[218]; // extract
  /*# engine.vhdl:342:25 */
  assign n4341 = {n4338, n4332, n4327, n4319, n4314, n4306, n4301};
  /*# engine.vhdl:114:18 */
  assign n4342 = r[37:6]; // extract
  /*# engine.vhdl:342:25 */
  always @*
    case (n4341)
      7'b1000000: n4343 = n4342;
      7'b0100000: n4343 = n4342;
      7'b0010000: n4343 = n4342;
      7'b0001000: n4343 = n4342;
      7'b0000100: n4343 = n4312;
      7'b0000010: n4343 = n4342;
      7'b0000001: n4343 = n4342;
      default: n4343 = n4342;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4344 = r[69:38]; // extract
  /*# engine.vhdl:342:25 */
  always @*
    case (n4341)
      7'b1000000: n4345 = n4344;
      7'b0100000: n4345 = n4344;
      7'b0010000: n4345 = n4325;
      7'b0001000: n4345 = n4344;
      7'b0000100: n4345 = n4344;
      7'b0000010: n4345 = n4344;
      7'b0000001: n4345 = n4344;
      default: n4345 = n4344;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4346 = r[218]; // extract
  /*# engine.vhdl:342:25 */
  always @*
    case (n4341)
      7'b1000000: n4347 = n4346;
      7'b0100000: n4347 = n4346;
      7'b0010000: n4347 = n4346;
      7'b0001000: n4347 = n4346;
      7'b0000100: n4347 = n4346;
      7'b0000010: n4347 = n4346;
      7'b0000001: n4347 = n4346;
      default: n4347 = 1'b0;
    endcase
  /*# engine.vhdl:342:25 */
  always @*
    case (n4341)
      7'b1000000: n4349 = n5842;
      7'b0100000: n4349 = n4330;
      7'b0010000: n4349 = n4322;
      7'b0001000: n4349 = n4317;
      7'b0000100: n4349 = n4309;
      7'b0000010: n4349 = n4304;
      7'b0000001: n4349 = 1'b1;
      default: n4349 = n4339;
    endcase
  /*# engine.vhdl:340:21 */
  assign n4351 = n3785 == 3'b000;
  /*# engine.vhdl:354:46 */
  assign n4352 = instr[2:0]; // extract
  /*# engine.vhdl:355:44 */
  assign n4354 = instr[7:6]; // extract
  /*# engine.vhdl:355:30 */
  assign n4355 = {29'b0, n4354};  // uext
  /*# engine.vhdl:356:63 */
  assign n4356 = instr[4:0]; // extract
  /*# engine.vhdl:356:83 */
  assign n4360 = instr[8]; // extract
  /*# engine.vhdl:356:78 */
  assign n4361 = n5843 == n4360;
  /*# engine.vhdl:356:29 */
  assign n4363 = n4355 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:357:63 */
  assign n4364 = instr[4:0]; // extract
  /*# engine.vhdl:357:83 */
  assign n4368 = instr[8]; // extract
  /*# engine.vhdl:357:78 */
  assign n4369 = n5844 == n4368;
  /*# engine.vhdl:357:29 */
  assign n4371 = n4355 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:359:56 */
  assign n4374 = instr[8]; // extract
  /*# engine.vhdl:359:51 */
  assign n4375 = n5845 == n4374;
  /*# engine.vhdl:360:46 */
  assign n4376 = instr[8]; // extract
  /*# engine.vhdl:360:39 */
  assign n4377 = n4376 & n4375;
  /*# engine.vhdl:360:33 */
  assign n4383 = n4377 ? n5880 : 8'b00000000;
  /*# engine.vhdl:358:29 */
  assign n4385 = n4355 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:364:52 */
  assign n4386 = instr[5:0]; // extract
  /*# engine.vhdl:364:38 */
  assign n4387 = {25'b0, n4386};  // uext
  /*# engine.vhdl:365:37 */
  assign n4389 = n4387 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:367:64 */
  assign n4390 = r[177:146]; // extract
  /*# engine.vhdl:367:60 */
  assign n4391 = tb24 - n4390;
  /*# engine.vhdl:368:52 */
  assign n4393 = $signed(n4391) >= $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:366:37 */
  assign n4395 = n4387 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:369:37 */
  assign n4397 = n4387 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:370:55 */
  assign n4398 = r[496:494]; // extract
  /*# engine.vhdl:370:60 */
  assign n4399 = {28'b0, n4398};  // uext
  /*# engine.vhdl:370:60 */
  assign n4401 = n4399 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:370:37 */
  assign n4403 = n4387 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:371:55 */
  assign n4404 = r[499:497]; // extract
  /*# engine.vhdl:371:60 */
  assign n4405 = {28'b0, n4404};  // uext
  /*# engine.vhdl:371:60 */
  assign n4407 = $unsigned(n4405) < $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:371:37 */
  assign n4409 = n4387 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:364:33 */
  assign n4410 = {n4409, n4403, n4397, n4395, n4389};
  /*# engine.vhdl:364:33 */
  always @*
    case (n4410)
      5'b10000: n4412 = n4407;
      5'b01000: n4412 = n4401;
      5'b00100: n4412 = n3722;
      5'b00010: n4412 = n4393;
      5'b00001: n4412 = n3781;
      default: n4412 = 1'b1;
    endcase
  /*# engine.vhdl:355:25 */
  assign n4414 = {n4385, n4371, n4363};
  /*# engine.vhdl:355:25 */
  always @*
    case (n4414)
      3'b100: n4415 = n4375;
      3'b010: n4415 = n4369;
      3'b001: n4415 = n4361;
      default: n4415 = n4412;
    endcase
  /*# engine.vhdl:355:25 */
  always @*
    case (n4414)
      3'b100: n4417 = n4383;
      3'b010: n4417 = 8'b00000000;
      3'b001: n4417 = 8'b00000000;
      default: n4417 = 8'b00000000;
    endcase
  /*# engine.vhdl:375:34 */
  assign n4419 = ~n4415;
  /*# engine.vhdl:353:21 */
  assign n4421 = n3785 == 3'b001;
  /*# engine.vhdl:378:31 */
  assign n4422 = instr[8:6]; // extract
  /*# engine.vhdl:378:44 */
  assign n4423 = {28'b0, n4422};  // uext
  /*# engine.vhdl:378:44 */
  assign n4425 = n4423 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:378:25 */
  assign n4427 = n4425 ? 1'b0 : n3722;
  /*# engine.vhdl:382:43 */
  assign n4428 = n4137 | n4224;
  /*# engine.vhdl:145:18 */
  assign n4429 = {n3976, n3975};
  /*# engine.vhdl:384:54 */
  assign n4430 = n4429 & n3913;
  /*# engine.vhdl:384:43 */
  assign n4431 = n4137 | n4430;
  /*# engine.vhdl:381:25 */
  assign n4432 = n3984 ? n4428 : n4431;
  /*# engine.vhdl:189:20 */
  assign n4437 = n3617[128]; // extract
  /*# engine.vhdl:190:35 */
  assign n4438 = r[360:329]; // extract
  /*# engine.vhdl:190:22 */
  assign n4440 = n4438 << 31'b0000000000000000000000000000001;
  /*# engine.vhdl:191:26 */
  assign n4441 = r[360]; // extract
  /*# engine.vhdl:191:31 */
  assign n4442 = n4441 ^ n3978;
  /*# engine.vhdl:192:36 */
  assign n4443 = n3617[127:96]; // extract
  /*# engine.vhdl:192:28 */
  assign n4444 = n4440 ^ n4443;
  /*# engine.vhdl:191:17 */
  assign n4445 = n4442 ? n4444 : n4440;
  /*# engine.vhdl:195:36 */
  assign n4446 = r[360:329]; // extract
  /*# engine.vhdl:195:22 */
  assign n4448 = n4446 >> 31'b0000000000000000000000000000001;
  /*# engine.vhdl:196:26 */
  assign n4449 = r[329]; // extract
  /*# engine.vhdl:196:30 */
  assign n4450 = n4449 ^ n3978;
  /*# engine.vhdl:197:36 */
  assign n4451 = n3617[127:96]; // extract
  /*# engine.vhdl:197:28 */
  assign n4452 = n4448 ^ n4451;
  /*# engine.vhdl:196:17 */
  assign n4453 = n4450 ? n4452 : n4448;
  /*# engine.vhdl:189:13 */
  assign n4454 = n4437 ? n4445 : n4453;
  /*# engine.vhdl:171:20 */
  assign n4460 = r[363:361]; // extract
  /*# engine.vhdl:175:20 */
  assign n4462 = n3617[133]; // extract
  /*# engine.vhdl:175:41 */
  assign n4463 = ~n3978;
  /*# engine.vhdl:175:34 */
  assign n4464 = n4463 & n4462;
  /*# engine.vhdl:177:23 */
  assign n4465 = n3617[133]; // extract
  /*# engine.vhdl:177:31 */
  assign n4466 = ~n4465;
  /*# engine.vhdl:177:49 */
  assign n4467 = r[364]; // extract
  /*# engine.vhdl:177:44 */
  assign n4468 = n3978 != n4467;
  /*# engine.vhdl:177:37 */
  assign n4469 = n4468 & n4466;
  /*# engine.vhdl:179:21 */
  assign n4470 = {28'b0, n4460};  // uext
  /*# engine.vhdl:179:21 */
  assign n4472 = n4470 != 31'b0000000000000000000000000000111;
  /*# engine.vhdl:180:24 */
  assign n4474 = n4460 + 3'b001;
  /*# engine.vhdl:179:13 */
  assign n4475 = n4472 ? n4474 : n4460;
  /*# engine.vhdl:177:13 */
  assign n4477 = n4469 ? 3'b001 : n4475;
  /*# engine.vhdl:175:13 */
  assign n4479 = n4464 ? 3'b000 : n4477;
  /*# engine.vhdl:202:20 */
  assign n4480 = n3617[136:134]; // extract
  /*# engine.vhdl:202:29 */
  assign n4481 = {28'b0, n4480};  // uext
  /*# engine.vhdl:202:29 */
  assign n4483 = n4481 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:114:18 */
  assign n4484 = r[69:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n4485 = r[223:102]; // extract
  /*# engine.vhdl:114:18 */
  assign n4486 = r[499:366]; // extract
  /*# engine.vhdl:114:18 */
  assign n4487 = {n4486, n3973, n3978, n4479, n4454, n3768, n4427, n3723, n3777, n3774, n4485, n4432, n4484};
  /*# engine.vhdl:202:40 */
  assign n4488 = n4487[363:361]; // extract
  /*# engine.vhdl:202:50 */
  assign n4489 = n3617[136:134]; // extract
  /*# engine.vhdl:202:44 */
  assign n4490 = n4488 == n4489;
  /*# engine.vhdl:202:34 */
  assign n4491 = n4490 & n4483;
  /*# engine.vhdl:114:18 */
  assign n4493 = r[218]; // extract
  /*# engine.vhdl:386:25 */
  assign n4494 = n4497 ? 1'b1 : n4493;
  /*# engine.vhdl:386:25 */
  assign n4495 = {n3978, n4479, n4454};
  /*# engine.vhdl:386:25 */
  assign n4497 = n4491 & n3961;
  /*# engine.vhdl:114:18 */
  assign n4498 = r[364:329]; // extract
  /*# engine.vhdl:386:25 */
  assign n4499 = n3961 ? n4495 : n4498;
  /*# engine.vhdl:390:37 */
  assign n4500 = r[139:134]; // extract
  /*# engine.vhdl:390:28 */
  assign n4501 = {1'b0, n4500};  // uext
  /*# engine.vhdl:390:49 */
  assign n4503 = {1'b0, n3905};  // uext
  /*# engine.vhdl:390:49 */
  assign n4504 = n4501 + n4503;
  /*# engine.vhdl:390:55 */
  assign n4505 = {24'b0, n4504};  // uext
  /*# engine.vhdl:390:55 */
  assign n4507 = $unsigned(n4505) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:393:44 */
  assign n4509 = r[139:134]; // extract
  /*# engine.vhdl:393:52 */
  assign n4511 = n4509 + n3905;
  /*# engine.vhdl:390:25 */
  assign n4512 = n4507 ? 6'b100000 : n4511;
  /*# engine.vhdl:377:21 */
  assign n4514 = n3785 == 3'b010;
  /*# engine.vhdl:397:37 */
  assign n4515 = r[133:102]; // extract
  /*# engine.vhdl:397:41 */
  assign n4516 = n4515 & n3913;
  /*# engine.vhdl:397:50 */
  assign n4517 = n3984 ? n4516 : n4518;
  /*# engine.vhdl:397:78 */
  assign n4518 = n4224 & n3913;
  /*# engine.vhdl:400:37 */
  assign n4519 = r[145:140]; // extract
  /*# engine.vhdl:400:28 */
  assign n4520 = {1'b0, n4519};  // uext
  /*# engine.vhdl:400:49 */
  assign n4522 = {1'b0, n3905};  // uext
  /*# engine.vhdl:400:49 */
  assign n4523 = n4520 + n4522;
  /*# engine.vhdl:400:55 */
  assign n4524 = {24'b0, n4523};  // uext
  /*# engine.vhdl:400:55 */
  assign n4526 = $unsigned(n4524) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:403:44 */
  assign n4528 = r[145:140]; // extract
  /*# engine.vhdl:403:52 */
  assign n4530 = n4528 + n3905;
  /*# engine.vhdl:400:25 */
  assign n4531 = n4526 ? 6'b100000 : n4530;
  /*# engine.vhdl:405:44 */
  assign n4532 = instr[8:6]; // extract
  /*# engine.vhdl:405:30 */
  assign n4533 = {28'b0, n4532};  // uext
  /*# engine.vhdl:407:40 */
  assign n4534 = n3617[129]; // extract
  /*# engine.vhdl:407:61 */
  assign n4535 = {26'b0, n3905};  // uext
  /*# engine.vhdl:407:61 */
  assign n4537 = n4535 == 32'b00000000000000000000000000000001;
  /*# engine.vhdl:407:53 */
  assign n4538 = n4537 & n4534;
  /*# engine.vhdl:408:50 */
  assign n4540 = n4517[0]; // extract
  /*# engine.vhdl:189:20 */
  assign n4544 = n3617[128]; // extract
  /*# engine.vhdl:190:35 */
  assign n4545 = r[360:329]; // extract
  /*# engine.vhdl:190:22 */
  assign n4547 = n4545 << 31'b0000000000000000000000000000001;
  /*# engine.vhdl:191:26 */
  assign n4548 = r[360]; // extract
  /*# engine.vhdl:191:31 */
  assign n4549 = n4548 ^ n4540;
  /*# engine.vhdl:192:36 */
  assign n4550 = n3617[127:96]; // extract
  /*# engine.vhdl:192:28 */
  assign n4551 = n4547 ^ n4550;
  /*# engine.vhdl:191:17 */
  assign n4552 = n4549 ? n4551 : n4547;
  /*# engine.vhdl:195:36 */
  assign n4553 = r[360:329]; // extract
  /*# engine.vhdl:195:22 */
  assign n4555 = n4553 >> 31'b0000000000000000000000000000001;
  /*# engine.vhdl:196:26 */
  assign n4556 = r[329]; // extract
  /*# engine.vhdl:196:30 */
  assign n4557 = n4556 ^ n4540;
  /*# engine.vhdl:197:36 */
  assign n4558 = n3617[127:96]; // extract
  /*# engine.vhdl:197:28 */
  assign n4559 = n4555 ^ n4558;
  /*# engine.vhdl:196:17 */
  assign n4560 = n4557 ? n4559 : n4555;
  /*# engine.vhdl:189:13 */
  assign n4561 = n4544 ? n4552 : n4560;
  /*# engine.vhdl:171:20 */
  assign n4567 = r[363:361]; // extract
  /*# engine.vhdl:175:20 */
  assign n4569 = n3617[133]; // extract
  /*# engine.vhdl:175:41 */
  assign n4570 = ~n4540;
  /*# engine.vhdl:175:34 */
  assign n4571 = n4570 & n4569;
  /*# engine.vhdl:177:23 */
  assign n4572 = n3617[133]; // extract
  /*# engine.vhdl:177:31 */
  assign n4573 = ~n4572;
  /*# engine.vhdl:177:49 */
  assign n4574 = r[364]; // extract
  /*# engine.vhdl:177:44 */
  assign n4575 = n4540 != n4574;
  /*# engine.vhdl:177:37 */
  assign n4576 = n4575 & n4573;
  /*# engine.vhdl:179:21 */
  assign n4577 = {28'b0, n4567};  // uext
  /*# engine.vhdl:179:21 */
  assign n4579 = n4577 != 31'b0000000000000000000000000000111;
  /*# engine.vhdl:180:24 */
  assign n4581 = n4567 + 3'b001;
  /*# engine.vhdl:179:13 */
  assign n4582 = n4579 ? n4581 : n4567;
  /*# engine.vhdl:177:13 */
  assign n4584 = n4576 ? 3'b001 : n4582;
  /*# engine.vhdl:175:13 */
  assign n4586 = n4571 ? 3'b000 : n4584;
  /*# engine.vhdl:202:20 */
  assign n4587 = n3617[136:134]; // extract
  /*# engine.vhdl:202:29 */
  assign n4588 = {28'b0, n4587};  // uext
  /*# engine.vhdl:202:29 */
  assign n4590 = n4588 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:114:18 */
  assign n4591 = r[101:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n4592 = r[139:134]; // extract
  /*# engine.vhdl:114:18 */
  assign n4593 = r[223:146]; // extract
  /*# engine.vhdl:114:18 */
  assign n4594 = r[499:366]; // extract
  /*# engine.vhdl:114:18 */
  assign n4595 = {n4594, n3973, n4540, n4586, n4561, n3768, n3722, n3723, n3777, n3774, n4593, n4531, n4592, n4137, n4591};
  /*# engine.vhdl:202:40 */
  assign n4596 = n4595[363:361]; // extract
  /*# engine.vhdl:202:50 */
  assign n4597 = n3617[136:134]; // extract
  /*# engine.vhdl:202:44 */
  assign n4598 = n4596 == n4597;
  /*# engine.vhdl:202:34 */
  assign n4599 = n4598 & n4590;
  /*# engine.vhdl:114:18 */
  assign n4601 = r[218]; // extract
  /*# engine.vhdl:407:33 */
  assign n4602 = n4668 ? 1'b1 : n4601;
  /*# engine.vhdl:409:50 */
  assign n4604 = n4517[0]; // extract
  /*# engine.vhdl:212:20 */
  assign n4610 = n3617[131]; // extract
  /*# engine.vhdl:213:25 */
  assign n4611 = r[365]; // extract
  /*# engine.vhdl:213:34 */
  assign n4612 = ~n4604;
  /*# engine.vhdl:213:30 */
  assign n4613 = n4611 ^ n4612;
  /*# engine.vhdl:212:13 */
  assign n4614 = n4610 ? n4613 : n4604;
  /*# engine.vhdl:216:35 */
  assign n4615 = ~n4614;
  /*# engine.vhdl:217:13 */
  assign n4646 = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, n4615, n4614};
  /*# engine.vhdl:217:20 */
  assign n4648 = n3617[132]; // extract
  /*# engine.vhdl:218:32 */
  assign n4650 = n3617[9:5]; // extract
  /*# engine.vhdl:220:32 */
  assign n4654 = n3617[9:5]; // extract
  /*# engine.vhdl:407:33 */
  assign n4657 = n4672 ? n4650 : n4654;
  /*# engine.vhdl:217:13 */
  assign n4660 = n4648 ? 6'b000010 : 6'b000001;
  /*# engine.vhdl:407:33 */
  assign n4666 = {n4614, n4540, n4586, n4561};
  /*# engine.vhdl:407:33 */
  assign n4668 = n4599 & n4538;
  /*# engine.vhdl:114:18 */
  assign n4669 = r[364:329]; // extract
  /*# engine.vhdl:114:18 */
  assign n4670 = {n3973, n4669};
  /*# engine.vhdl:407:33 */
  assign n4671 = n4538 ? n4666 : n4670;
  /*# engine.vhdl:407:33 */
  assign n4672 = n4648 & n4538;
  /*# engine.vhdl:407:33 */
  assign n4673 = n4538 ? n4660 : n3905;
  /*# engine.vhdl:407:33 */
  assign n4674 = n4538 ? n4646 : n4517;
  /*# engine.vhdl:406:29 */
  assign n4676 = n4533 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:413:29 */
  assign n4678 = n4533 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:414:29 */
  assign n4680 = n4533 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:415:54 */
  assign n4682 = n3617[9:5]; // extract
  /*# engine.vhdl:415:29 */
  assign n4687 = n4533 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:416:51 */
  assign n4688 = n4517[5:0]; // extract
  /*# engine.vhdl:416:29 */
  assign n4690 = n4533 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:417:29 */
  assign n4692 = n4533 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:418:29 */
  assign n4695 = n4533 == 31'b0000000000000000000000000000111;
  /*# engine.vhdl:405:25 */
  assign n4696 = {n4695, n4692, n4690, n4687, n4680, n4678, n4676};
  /*# engine.vhdl:114:18 */
  assign n4697 = r[37:6]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4698 = n4697;
      7'b0100000: n4698 = n4697;
      7'b0010000: n4698 = n4697;
      7'b0001000: n4698 = n4697;
      7'b0000100: n4698 = n4697;
      7'b0000010: n4698 = n4517;
      7'b0000001: n4698 = n4697;
      default: n4698 = n4697;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4699 = r[69:38]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4700 = n4699;
      7'b0100000: n4700 = n4699;
      7'b0010000: n4700 = n4699;
      7'b0001000: n4700 = n4699;
      7'b0000100: n4700 = n4517;
      7'b0000010: n4700 = n4699;
      7'b0000001: n4700 = n4699;
      default: n4700 = n4699;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4701 = r[101:70]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4702 = n4517;
      7'b0100000: n4702 = n4701;
      7'b0010000: n4702 = n4701;
      7'b0001000: n4702 = n4701;
      7'b0000100: n4702 = n4701;
      7'b0000010: n4702 = n4701;
      7'b0000001: n4702 = n4701;
      default: n4702 = n4701;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4703 = r[139:134]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4704 = n3905;
      7'b0100000: n4704 = n4703;
      7'b0010000: n4704 = n4703;
      7'b0001000: n4704 = n4703;
      7'b0000100: n4704 = n4703;
      7'b0000010: n4704 = n4703;
      7'b0000001: n4704 = n4703;
      default: n4704 = n4703;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4705 = r[177:146]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4706 = n4705;
      7'b0100000: n4706 = n4517;
      7'b0010000: n4706 = n4705;
      7'b0001000: n4706 = n4705;
      7'b0000100: n4706 = n4705;
      7'b0000010: n4706 = n4705;
      7'b0000001: n4706 = n4705;
      default: n4706 = n4705;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4707 = r[218]; // extract
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4708 = n4707;
      7'b0100000: n4708 = n4707;
      7'b0010000: n4708 = n4707;
      7'b0001000: n4708 = n4707;
      7'b0000100: n4708 = n4707;
      7'b0000010: n4708 = n4707;
      7'b0000001: n4708 = n4602;
      default: n4708 = n4707;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4709 = r[364:329]; // extract
  /*# engine.vhdl:114:18 */
  assign n4710 = {n3973, n4709};
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4711 = n4710;
      7'b0100000: n4711 = n4710;
      7'b0010000: n4711 = n4710;
      7'b0001000: n4711 = n4710;
      7'b0000100: n4711 = n4710;
      7'b0000010: n4711 = n4710;
      7'b0000001: n4711 = n4671;
      default: n4711 = n4710;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4712 = n4296;
      7'b0100000: n4712 = n4296;
      7'b0010000: n4712 = n4688;
      7'b0001000: n4712 = n4296;
      7'b0000100: n4712 = n4296;
      7'b0000010: n4712 = n4296;
      7'b0000001: n4712 = n4296;
      default: n4712 = n4296;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4715 = 1'b0;
      7'b0100000: n4715 = 1'b0;
      7'b0010000: n4715 = 1'b1;
      7'b0001000: n4715 = 1'b0;
      7'b0000100: n4715 = 1'b0;
      7'b0000010: n4715 = 1'b0;
      7'b0000001: n4715 = 1'b0;
      default: n4715 = 1'b0;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4719 = 1'b0;
      7'b0100000: n4719 = 1'b0;
      7'b0010000: n4719 = 1'b0;
      7'b0001000: n4719 = 1'b1;
      7'b0000100: n4719 = 1'b0;
      7'b0000010: n4719 = 1'b0;
      7'b0000001: n4719 = 1'b1;
      default: n4719 = 1'b0;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4723 = 1'b0;
      7'b0100000: n4723 = 1'b0;
      7'b0010000: n4723 = 1'b0;
      7'b0001000: n4723 = 1'b1;
      7'b0000100: n4723 = 1'b0;
      7'b0000010: n4723 = 1'b0;
      7'b0000001: n4723 = 1'b0;
      default: n4723 = 1'b0;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4725 = 5'b00000;
      7'b0100000: n4725 = 5'b00000;
      7'b0010000: n4725 = 5'b00000;
      7'b0001000: n4725 = n4682;
      7'b0000100: n4725 = 5'b00000;
      7'b0000010: n4725 = 5'b00000;
      7'b0000001: n4725 = n4657;
      default: n4725 = 5'b00000;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4727 = 6'b000000;
      7'b0100000: n4727 = 6'b000000;
      7'b0010000: n4727 = 6'b000000;
      7'b0001000: n4727 = n3905;
      7'b0000100: n4727 = 6'b000000;
      7'b0000010: n4727 = 6'b000000;
      7'b0000001: n4727 = n4673;
      default: n4727 = 6'b000000;
    endcase
  /*# engine.vhdl:405:25 */
  always @*
    case (n4696)
      7'b1000000: n4729 = 32'b00000000000000000000000000000000;
      7'b0100000: n4729 = 32'b00000000000000000000000000000000;
      7'b0010000: n4729 = 32'b00000000000000000000000000000000;
      7'b0001000: n4729 = n4517;
      7'b0000100: n4729 = 32'b00000000000000000000000000000000;
      7'b0000010: n4729 = 32'b00000000000000000000000000000000;
      7'b0000001: n4729 = n4674;
      default: n4729 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:396:21 */
  assign n4731 = n3785 == 3'b011;
  /*# engine.vhdl:423:44 */
  assign n4732 = instr[8:7]; // extract
  /*# engine.vhdl:423:30 */
  assign n4733 = {29'b0, n4732};  // uext
  /*# engine.vhdl:425:44 */
  assign n4734 = instr[6]; // extract
  /*# engine.vhdl:425:60 */
  assign n4735 = r[139:134]; // extract
  /*# engine.vhdl:425:74 */
  assign n4736 = n3617[57:52]; // extract
  /*# engine.vhdl:425:68 */
  assign n4737 = $unsigned(n4735) < $unsigned(n4736);
  /*# engine.vhdl:425:54 */
  assign n4738 = n4737 & n4734;
  /*# engine.vhdl:425:36 */
  assign n4739 = ~n4738;
  /*# engine.vhdl:426:42 */
  assign n4740 = r[499:497]; // extract
  /*# engine.vhdl:426:47 */
  assign n4741 = {28'b0, n4740};  // uext
  /*# engine.vhdl:426:47 */
  assign n4743 = $unsigned(n4741) >= $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:427:47 */
  assign n4744 = instr[5]; // extract
  /*# engine.vhdl:114:18 */
  assign n4748 = r[101:70]; // extract
  /*# engine.vhdl:427:41 */
  assign n4749 = n4744 ? n4748 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:114:18 */
  assign n4750 = r[139:134]; // extract
  /*# engine.vhdl:427:41 */
  assign n4751 = n4744 ? n4750 : 6'b000000;
  /*# engine.vhdl:114:18 */
  assign n4752 = r[218]; // extract
  /*# engine.vhdl:427:41 */
  assign n4753 = n4744 ? n4752 : 1'b1;
  /*# engine.vhdl:427:41 */
  assign n4756 = n4744 ? 1'b1 : 1'b0;
  /*# engine.vhdl:436:53 */
  assign n4757 = r[101:70]; // extract
  /*# engine.vhdl:426:37 */
  assign n4760 = n4743 ? n4749 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:426:37 */
  assign n4761 = n4743 ? n4751 : 6'b000000;
  /*# engine.vhdl:114:18 */
  assign n4762 = r[218]; // extract
  /*# engine.vhdl:425:33 */
  assign n4763 = n4776 ? n4753 : n4762;
  /*# engine.vhdl:426:37 */
  assign n4765 = n4743 ? n4756 : 1'b0;
  /*# engine.vhdl:426:37 */
  assign n4768 = n4743 ? 1'b0 : 1'b1;
  /*# engine.vhdl:426:37 */
  assign n4770 = n4743 ? 32'b00000000000000000000000000000000 : n4757;
  /*# engine.vhdl:114:18 */
  assign n4771 = r[101:70]; // extract
  /*# engine.vhdl:425:33 */
  assign n4772 = n4739 ? n4760 : n4771;
  /*# engine.vhdl:114:18 */
  assign n4773 = r[139:134]; // extract
  /*# engine.vhdl:425:33 */
  assign n4774 = n4739 ? n4761 : n4773;
  /*# engine.vhdl:425:33 */
  assign n4776 = n4743 & n4739;
  /*# engine.vhdl:425:33 */
  assign n4778 = n4739 ? n4765 : 1'b0;
  /*# engine.vhdl:425:33 */
  assign n4780 = n4739 ? n4768 : 1'b0;
  /*# engine.vhdl:425:33 */
  assign n4782 = n4739 ? n4770 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:424:29 */
  assign n4784 = n4733 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:442:44 */
  assign n4785 = instr[6]; // extract
  /*# engine.vhdl:442:60 */
  assign n4786 = r[145:140]; // extract
  /*# engine.vhdl:442:74 */
  assign n4787 = n3617[63:58]; // extract
  /*# engine.vhdl:442:68 */
  assign n4788 = $unsigned(n4786) < $unsigned(n4787);
  /*# engine.vhdl:442:54 */
  assign n4789 = n4788 & n4785;
  /*# engine.vhdl:442:36 */
  assign n4790 = ~n4789;
  /*# engine.vhdl:443:42 */
  assign n4791 = r[496:494]; // extract
  /*# engine.vhdl:443:47 */
  assign n4792 = {28'b0, n4791};  // uext
  /*# engine.vhdl:443:47 */
  assign n4794 = n4792 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:444:47 */
  assign n4795 = instr[5]; // extract
  /*# engine.vhdl:447:56 */
  assign n4796 = r[37:6]; // extract
  /*# engine.vhdl:114:18 */
  assign n4798 = r[133:102]; // extract
  /*# engine.vhdl:444:41 */
  assign n4799 = n4795 ? n4798 : n4796;
  /*# engine.vhdl:114:18 */
  assign n4800 = r[145:140]; // extract
  /*# engine.vhdl:444:41 */
  assign n4801 = n4795 ? n4800 : 6'b000000;
  /*# engine.vhdl:444:41 */
  assign n4804 = n4795 ? 1'b1 : 1'b0;
  /*# engine.vhdl:452:54 */
  assign n4805 = r[429:398]; // extract
  /*# engine.vhdl:443:37 */
  assign n4807 = n4794 ? n4799 : n4805;
  /*# engine.vhdl:443:37 */
  assign n4808 = n4794 ? n4801 : 6'b000000;
  /*# engine.vhdl:443:37 */
  assign n4810 = n4794 ? n4804 : 1'b0;
  /*# engine.vhdl:443:37 */
  assign n4813 = n4794 ? 1'b0 : 1'b1;
  /*# engine.vhdl:114:18 */
  assign n4814 = r[133:102]; // extract
  /*# engine.vhdl:442:33 */
  assign n4815 = n4790 ? n4807 : n4814;
  /*# engine.vhdl:114:18 */
  assign n4816 = r[145:140]; // extract
  /*# engine.vhdl:442:33 */
  assign n4817 = n4790 ? n4808 : n4816;
  /*# engine.vhdl:442:33 */
  assign n4819 = n4790 ? n4810 : 1'b0;
  /*# engine.vhdl:442:33 */
  assign n4821 = n4790 ? n4813 : 1'b0;
  /*# engine.vhdl:441:29 */
  assign n4823 = n4733 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:457:54 */
  assign n4824 = instr[2:0]; // extract
  /*# engine.vhdl:458:39 */
  assign n4826 = instr[6]; // extract
  /*# engine.vhdl:460:41 */
  assign n4831 = r[223]; // extract
  /*# engine.vhdl:460:50 */
  assign n4832 = ~n4831;
  /*# engine.vhdl:462:43 */
  assign n4837 = instr[5]; // extract
  /*# engine.vhdl:114:18 */
  assign n4839 = r[223]; // extract
  /*# engine.vhdl:462:37 */
  assign n4840 = n4837 ? 1'b1 : n4839;
  /*# engine.vhdl:462:37 */
  assign n4843 = n4837 ? 1'b1 : 1'b0;
  /*# engine.vhdl:468:40 */
  assign n4846 = ~n5951;
  /*# engine.vhdl:114:18 */
  assign n4848 = r[223]; // extract
  /*# engine.vhdl:468:37 */
  assign n4849 = n4846 ? 1'b0 : n4848;
  /*# engine.vhdl:460:33 */
  assign n4850 = n4832 ? n4840 : n4849;
  /*# engine.vhdl:460:33 */
  assign n4851 = n4832 ? n4843 : n5951;
  /*# engine.vhdl:460:33 */
  assign n4853 = n4832 ? n5950 : 8'b00000000;
  /*# engine.vhdl:114:18 */
  assign n4854 = r[223]; // extract
  /*# engine.vhdl:458:33 */
  assign n4855 = n4826 ? n4854 : n4850;
  /*# engine.vhdl:458:33 */
  assign n4857 = n4826 ? 1'b0 : n4851;
  /*# engine.vhdl:458:33 */
  assign n4859 = n4826 ? 8'b00000000 : n4853;
  /*# engine.vhdl:458:33 */
  assign n4861 = n4826 ? n5915 : 8'b00000000;
  /*# engine.vhdl:456:29 */
  assign n4863 = n4733 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:423:25 */
  assign n4864 = {n4863, n4823, n4784};
  /*# engine.vhdl:114:18 */
  assign n4865 = r[101:70]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4866 = n4865;
      3'b010: n4866 = n4865;
      3'b001: n4866 = n4772;
      default: n4866 = n4865;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4867 = r[133:102]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4868 = n4867;
      3'b010: n4868 = n4815;
      3'b001: n4868 = n4867;
      default: n4868 = n4867;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4869 = r[139:134]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4870 = n4869;
      3'b010: n4870 = n4869;
      3'b001: n4870 = n4774;
      default: n4870 = n4869;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4871 = r[145:140]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4872 = n4871;
      3'b010: n4872 = n4817;
      3'b001: n4872 = n4871;
      default: n4872 = n4871;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4873 = r[218]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4874 = n4873;
      3'b010: n4874 = n4873;
      3'b001: n4874 = n4763;
      default: n4874 = n4873;
    endcase
  /*# engine.vhdl:114:18 */
  assign n4875 = r[223]; // extract
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4876 = n4855;
      3'b010: n4876 = n4875;
      3'b001: n4876 = n4875;
      default: n4876 = n4875;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4878 = n4857;
      3'b010: n4878 = n4819;
      3'b001: n4878 = n4778;
      default: n4878 = 1'b0;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4880 = n4859;
      3'b010: n4880 = 8'b00000000;
      3'b001: n4880 = 8'b00000000;
      default: n4880 = 8'b00000000;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4882 = n4861;
      3'b010: n4882 = 8'b00000000;
      3'b001: n4882 = 8'b00000000;
      default: n4882 = 8'b00000000;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4884 = 1'b0;
      3'b010: n4884 = n4821;
      3'b001: n4884 = 1'b0;
      default: n4884 = 1'b0;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4886 = 1'b0;
      3'b010: n4886 = 1'b0;
      3'b001: n4886 = n4780;
      default: n4886 = 1'b0;
    endcase
  /*# engine.vhdl:423:25 */
  always @*
    case (n4864)
      3'b100: n4888 = 32'b00000000000000000000000000000000;
      3'b010: n4888 = 32'b00000000000000000000000000000000;
      3'b001: n4888 = n4782;
      default: n4888 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:422:21 */
  assign n4891 = n3785 == 3'b100;
  /*# engine.vhdl:476:47 */
  assign n4892 = instr[8:6]; // extract
  /*# engine.vhdl:477:47 */
  assign n4894 = instr[5:4]; // extract
  /*# engine.vhdl:478:47 */
  assign n4896 = instr[2:0]; // extract
  /*# engine.vhdl:479:42 */
  assign n4899 = {28'b0, n4896};  // uext
  /*# engine.vhdl:479:55 */
  assign n4900 = r[37:6]; // extract
  /*# engine.vhdl:479:60 */
  assign n4901 = r[69:38]; // extract
  /*# engine.vhdl:479:71 */
  assign n4902 = r[101:70]; // extract
  /*# engine.vhdl:479:78 */
  assign n4903 = r[133:102]; // extract
  /*# engine.vhdl:236:17 */
  assign n4909 = n4899 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:237:17 */
  assign n4911 = n4899 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:238:17 */
  assign n4913 = n4899 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:239:17 */
  assign n4916 = n4899 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:240:17 */
  assign n4918 = n4899 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:241:17 */
  assign n4920 = n4899 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:242:17 */
  assign n4922 = n4899 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:235:13 */
  assign n4923 = {n4922, n4920, n4918, n4916, n4913, n4911, n4909};
  /*# engine.vhdl:235:13 */
  always @*
    case (n4923)
      7'b1000000: n4924 = n4902;
      7'b0100000: n4924 = tb24;
      7'b0010000: n4924 = n3723;
      7'b0001000: n4924 = 32'b00000000000000000000000000000000;
      7'b0000100: n4924 = n4901;
      7'b0000010: n4924 = n4900;
      7'b0000001: n4924 = n5841;
      default: n4924 = n4903;
    endcase
  /*# engine.vhdl:480:33 */
  assign n4925 = {29'b0, n4896};  // uext
  /*# engine.vhdl:480:33 */
  assign n4927 = n4925 == 32'b00000000000000000000000000000100;
  /*# engine.vhdl:480:25 */
  assign n4929 = n4927 ? 1'b0 : n3722;
  /*# engine.vhdl:484:29 */
  assign n4931 = n4892 == 3'b000;
  /*# engine.vhdl:485:48 */
  assign n4932 = r[37:6]; // extract
  /*# engine.vhdl:485:29 */
  assign n4934 = n4892 == 3'b001;
  /*# engine.vhdl:486:48 */
  assign n4935 = r[69:38]; // extract
  /*# engine.vhdl:486:29 */
  assign n4937 = n4892 == 3'b010;
  /*# engine.vhdl:487:48 */
  assign n4938 = r[177:146]; // extract
  /*# engine.vhdl:487:29 */
  assign n4940 = n4892 == 3'b011;
  /*# engine.vhdl:488:55 */
  assign n4941 = r[5:0]; // extract
  /*# engine.vhdl:488:46 */
  assign n4942 = {26'b0, n4941};  // uext
  /*# engine.vhdl:488:29 */
  assign n4944 = n4892 == 3'b100;
  /*# engine.vhdl:489:48 */
  assign n4945 = r[101:70]; // extract
  /*# engine.vhdl:489:29 */
  assign n4947 = n4892 == 3'b101;
  /*# engine.vhdl:490:48 */
  assign n4948 = r[133:102]; // extract
  /*# engine.vhdl:490:29 */
  assign n4950 = n4892 == 3'b110;
  /*# engine.vhdl:491:60 */
  assign n4951 = r[197:178]; // extract
  /*# engine.vhdl:491:51 */
  assign n4952 = {12'b0, n4951};  // uext
  /*# engine.vhdl:483:25 */
  assign n4953 = {n4950, n4947, n4944, n4940, n4937, n4934, n4931};
  /*# engine.vhdl:483:25 */
  always @*
    case (n4953)
      7'b1000000: n4955 = n4948;
      7'b0100000: n4955 = n4945;
      7'b0010000: n4955 = n4942;
      7'b0001000: n4955 = n4938;
      7'b0000100: n4955 = n4935;
      7'b0000010: n4955 = n4932;
      7'b0000001: n4955 = 32'b00000000000000000000000000000000;
      default: n4955 = n4952;
    endcase
  /*# engine.vhdl:494:29 */
  assign n4957 = n4894 == 2'b00;
  /*# engine.vhdl:495:46 */
  assign n4958 = ~n4924;
  /*# engine.vhdl:495:29 */
  assign n4960 = n4894 == 2'b01;
  /*# engine.vhdl:496:50 */
  assign n4961 = n4955 + n4924;
  /*# engine.vhdl:496:29 */
  assign n4963 = n4894 == 2'b10;
  /*# engine.vhdl:498:44 */
  assign n4964 = n4955 - n4924;
  /*# engine.vhdl:499:53 */
  assign n4965 = $unsigned(n4955) < $unsigned(n4924);
  /*# engine.vhdl:499:44 */
  assign n4967 = n4965 ? 1'b1 : 1'b0;
  /*# engine.vhdl:493:25 */
  assign n4969 = {n4963, n4960, n4957};
  /*# engine.vhdl:114:18 */
  assign n4970 = r[218]; // extract
  /*# engine.vhdl:493:25 */
  always @*
    case (n4969)
      3'b100: n4971 = n4970;
      3'b010: n4971 = n4970;
      3'b001: n4971 = n4970;
      default: n4971 = n4967;
    endcase
  /*# engine.vhdl:493:25 */
  always @*
    case (n4969)
      3'b100: n4972 = n4961;
      3'b010: n4972 = n4958;
      3'b001: n4972 = n4924;
      default: n4972 = n4964;
    endcase
  /*# engine.vhdl:502:54 */
  assign n4974 = n3617[9:5]; // extract
  /*# engine.vhdl:502:79 */
  assign n4975 = n3617[30:25]; // extract
  /*# engine.vhdl:502:29 */
  assign n4980 = n4892 == 3'b000;
  /*# engine.vhdl:503:29 */
  assign n4982 = n4892 == 3'b001;
  /*# engine.vhdl:504:29 */
  assign n4984 = n4892 == 3'b010;
  /*# engine.vhdl:505:29 */
  assign n4986 = n4892 == 3'b011;
  /*# engine.vhdl:506:49 */
  assign n4987 = n4972[5:0]; // extract
  /*# engine.vhdl:506:29 */
  assign n4989 = n4892 == 3'b100;
  /*# engine.vhdl:507:29 */
  assign n4992 = n4892 == 3'b101;
  /*# engine.vhdl:508:29 */
  assign n4995 = n4892 == 3'b110;
  /*# engine.vhdl:509:57 */
  assign n4996 = n4972[19:0]; // extract
  /*# engine.vhdl:501:25 */
  assign n4998 = {n4995, n4992, n4989, n4986, n4984, n4982, n4980};
  /*# engine.vhdl:114:18 */
  assign n4999 = r[37:6]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5000 = n4999;
      7'b0100000: n5000 = n4999;
      7'b0010000: n5000 = n4999;
      7'b0001000: n5000 = n4999;
      7'b0000100: n5000 = n4999;
      7'b0000010: n5000 = n4972;
      7'b0000001: n5000 = n4999;
      default: n5000 = n4999;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5001 = r[69:38]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5002 = n5001;
      7'b0100000: n5002 = n5001;
      7'b0010000: n5002 = n5001;
      7'b0001000: n5002 = n5001;
      7'b0000100: n5002 = n4972;
      7'b0000010: n5002 = n5001;
      7'b0000001: n5002 = n5001;
      default: n5002 = n5001;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5003 = r[101:70]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5004 = n5003;
      7'b0100000: n5004 = n4972;
      7'b0010000: n5004 = n5003;
      7'b0001000: n5004 = n5003;
      7'b0000100: n5004 = n5003;
      7'b0000010: n5004 = n5003;
      7'b0000001: n5004 = n5003;
      default: n5004 = n5003;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5005 = r[133:102]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5006 = n4972;
      7'b0100000: n5006 = n5005;
      7'b0010000: n5006 = n5005;
      7'b0001000: n5006 = n5005;
      7'b0000100: n5006 = n5005;
      7'b0000010: n5006 = n5005;
      7'b0000001: n5006 = n5005;
      default: n5006 = n5005;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5007 = r[139:134]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5008 = n5007;
      7'b0100000: n5008 = 6'b000000;
      7'b0010000: n5008 = n5007;
      7'b0001000: n5008 = n5007;
      7'b0000100: n5008 = n5007;
      7'b0000010: n5008 = n5007;
      7'b0000001: n5008 = n5007;
      default: n5008 = n5007;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5009 = r[145:140]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5010 = 6'b000000;
      7'b0100000: n5010 = n5009;
      7'b0010000: n5010 = n5009;
      7'b0001000: n5010 = n5009;
      7'b0000100: n5010 = n5009;
      7'b0000010: n5010 = n5009;
      7'b0000001: n5010 = n5009;
      default: n5010 = n5009;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5011 = r[177:146]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5012 = n5011;
      7'b0100000: n5012 = n5011;
      7'b0010000: n5012 = n5011;
      7'b0001000: n5012 = n4972;
      7'b0000100: n5012 = n5011;
      7'b0000010: n5012 = n5011;
      7'b0000001: n5012 = n5011;
      default: n5012 = n5011;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5013 = r[197:178]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5014 = n5013;
      7'b0100000: n5014 = n5013;
      7'b0010000: n5014 = n5013;
      7'b0001000: n5014 = n5013;
      7'b0000100: n5014 = n5013;
      7'b0000010: n5014 = n5013;
      7'b0000001: n5014 = n5013;
      default: n5014 = n4996;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5015 = r[217:198]; // extract
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5016 = n5015;
      7'b0100000: n5016 = n5015;
      7'b0010000: n5016 = n5015;
      7'b0001000: n5016 = n5015;
      7'b0000100: n5016 = n5015;
      7'b0000010: n5016 = n5015;
      7'b0000001: n5016 = n5015;
      default: n5016 = 20'b00000000000000000000;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5017 = n4296;
      7'b0100000: n5017 = n4296;
      7'b0010000: n5017 = n4987;
      7'b0001000: n5017 = n4296;
      7'b0000100: n5017 = n4296;
      7'b0000010: n5017 = n4296;
      7'b0000001: n5017 = n4296;
      default: n5017 = n4296;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5020 = 1'b0;
      7'b0100000: n5020 = 1'b0;
      7'b0010000: n5020 = 1'b1;
      7'b0001000: n5020 = 1'b0;
      7'b0000100: n5020 = 1'b0;
      7'b0000010: n5020 = 1'b0;
      7'b0000001: n5020 = 1'b0;
      default: n5020 = 1'b0;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5023 = 1'b0;
      7'b0100000: n5023 = 1'b0;
      7'b0010000: n5023 = 1'b0;
      7'b0001000: n5023 = 1'b0;
      7'b0000100: n5023 = 1'b0;
      7'b0000010: n5023 = 1'b0;
      7'b0000001: n5023 = 1'b1;
      default: n5023 = 1'b0;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5025 = 5'b00000;
      7'b0100000: n5025 = 5'b00000;
      7'b0010000: n5025 = 5'b00000;
      7'b0001000: n5025 = 5'b00000;
      7'b0000100: n5025 = 5'b00000;
      7'b0000010: n5025 = 5'b00000;
      7'b0000001: n5025 = n4974;
      default: n5025 = 5'b00000;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5027 = 6'b000000;
      7'b0100000: n5027 = 6'b000000;
      7'b0010000: n5027 = 6'b000000;
      7'b0001000: n5027 = 6'b000000;
      7'b0000100: n5027 = 6'b000000;
      7'b0000010: n5027 = 6'b000000;
      7'b0000001: n5027 = n4975;
      default: n5027 = 6'b000000;
    endcase
  /*# engine.vhdl:501:25 */
  always @*
    case (n4998)
      7'b1000000: n5029 = 32'b00000000000000000000000000000000;
      7'b0100000: n5029 = 32'b00000000000000000000000000000000;
      7'b0010000: n5029 = 32'b00000000000000000000000000000000;
      7'b0001000: n5029 = 32'b00000000000000000000000000000000;
      7'b0000100: n5029 = 32'b00000000000000000000000000000000;
      7'b0000010: n5029 = 32'b00000000000000000000000000000000;
      7'b0000001: n5029 = n4972;
      default: n5029 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:475:21 */
  assign n5031 = n3785 == 3'b101;
  /*# engine.vhdl:513:42 */
  assign n5032 = instr[5:0]; // extract
  /*# engine.vhdl:513:32 */
  assign n5033 = {26'b0, n5032};  // uext
  /*# engine.vhdl:514:44 */
  assign n5034 = instr[8:6]; // extract
  /*# engine.vhdl:514:30 */
  assign n5035 = {28'b0, n5034};  // uext
  /*# engine.vhdl:515:54 */
  assign n5037 = n3617[14:10]; // extract
  /*# engine.vhdl:515:79 */
  assign n5038 = n3617[33:31]; // extract
  /*# engine.vhdl:162:13 */
  assign n5042 = {3'b0, n5038};  // uext
  /*# engine.vhdl:515:29 */
  assign n5044 = n5035 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:516:29 */
  assign n5046 = n5035 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:517:29 */
  assign n5048 = n5035 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:518:54 */
  assign n5050 = n3617[14:10]; // extract
  /*# engine.vhdl:518:79 */
  assign n5051 = n3617[33:31]; // extract
  /*# engine.vhdl:162:13 */
  assign n5055 = {3'b0, n5051};  // uext
  /*# engine.vhdl:518:29 */
  assign n5057 = n5035 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:519:52 */
  assign n5058 = n5033[19:0]; // extract
  /*# engine.vhdl:519:29 */
  assign n5061 = n5035 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:520:53 */
  assign n5062 = instr[5:0]; // extract
  /*# engine.vhdl:520:29 */
  assign n5065 = n5035 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:521:69 */
  assign n5066 = instr[1:0]; // extract
  /*# engine.vhdl:521:29 */
  assign n5069 = n5035 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:522:54 */
  assign n5070 = instr[0]; // extract
  /*# engine.vhdl:514:25 */
  assign n5071 = {n5069, n5065, n5061, n5057, n5048, n5046, n5044};
  /*# engine.vhdl:114:18 */
  assign n5072 = r[37:6]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5073 = n5072;
      7'b0100000: n5073 = n5072;
      7'b0010000: n5073 = n5072;
      7'b0001000: n5073 = n5072;
      7'b0000100: n5073 = n5072;
      7'b0000010: n5073 = n5033;
      7'b0000001: n5073 = n5072;
      default: n5073 = n5072;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5074 = r[69:38]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5075 = n5074;
      7'b0100000: n5075 = n5074;
      7'b0010000: n5075 = n5074;
      7'b0001000: n5075 = n5074;
      7'b0000100: n5075 = n5033;
      7'b0000010: n5075 = n5074;
      7'b0000001: n5075 = n5074;
      default: n5075 = n5074;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5076 = r[197:178]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5077 = n5076;
      7'b0100000: n5077 = n5076;
      7'b0010000: n5077 = n5058;
      7'b0001000: n5077 = n5076;
      7'b0000100: n5077 = n5076;
      7'b0000010: n5077 = n5076;
      7'b0000001: n5077 = n5076;
      default: n5077 = n5076;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5078 = r[217:198]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5079 = n5078;
      7'b0100000: n5079 = n5078;
      7'b0010000: n5079 = 20'b00000000000000000000;
      7'b0001000: n5079 = n5078;
      7'b0000100: n5079 = n5078;
      7'b0000010: n5079 = n5078;
      7'b0000001: n5079 = n5078;
      default: n5079 = n5078;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5080 = r[218]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5081 = n5080;
      7'b0100000: n5081 = n5080;
      7'b0010000: n5081 = n5080;
      7'b0001000: n5081 = n5080;
      7'b0000100: n5081 = n5080;
      7'b0000010: n5081 = n5080;
      7'b0000001: n5081 = n5080;
      default: n5081 = n5070;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5082 = r[261:256]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5083 = n5082;
      7'b0100000: n5083 = n5062;
      7'b0010000: n5083 = n5082;
      7'b0001000: n5083 = n5082;
      7'b0000100: n5083 = n5082;
      7'b0000010: n5083 = n5082;
      7'b0000001: n5083 = n5082;
      default: n5083 = n5082;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5084 = r[263:262]; // extract
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5085 = n5066;
      7'b0100000: n5085 = n5084;
      7'b0010000: n5085 = n5084;
      7'b0001000: n5085 = n5084;
      7'b0000100: n5085 = n5084;
      7'b0000010: n5085 = n5084;
      7'b0000001: n5085 = n5084;
      default: n5085 = n5084;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5086 = 1'b0;
      7'b0100000: n5086 = 1'b0;
      7'b0010000: n5086 = n3722;
      7'b0001000: n5086 = n3722;
      7'b0000100: n5086 = n3722;
      7'b0000010: n5086 = n3722;
      7'b0000001: n5086 = n3722;
      default: n5086 = n3722;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5090 = 1'b0;
      7'b0100000: n5090 = 1'b0;
      7'b0010000: n5090 = 1'b0;
      7'b0001000: n5090 = 1'b1;
      7'b0000100: n5090 = 1'b0;
      7'b0000010: n5090 = 1'b0;
      7'b0000001: n5090 = 1'b1;
      default: n5090 = 1'b0;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5094 = 1'b0;
      7'b0100000: n5094 = 1'b0;
      7'b0010000: n5094 = 1'b0;
      7'b0001000: n5094 = 1'b1;
      7'b0000100: n5094 = 1'b0;
      7'b0000010: n5094 = 1'b0;
      7'b0000001: n5094 = 1'b0;
      default: n5094 = 1'b0;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5096 = 5'b00000;
      7'b0100000: n5096 = 5'b00000;
      7'b0010000: n5096 = 5'b00000;
      7'b0001000: n5096 = n5050;
      7'b0000100: n5096 = 5'b00000;
      7'b0000010: n5096 = 5'b00000;
      7'b0000001: n5096 = n5037;
      default: n5096 = 5'b00000;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5098 = 6'b000000;
      7'b0100000: n5098 = 6'b000000;
      7'b0010000: n5098 = 6'b000000;
      7'b0001000: n5098 = n5055;
      7'b0000100: n5098 = 6'b000000;
      7'b0000010: n5098 = 6'b000000;
      7'b0000001: n5098 = n5042;
      default: n5098 = 6'b000000;
    endcase
  /*# engine.vhdl:514:25 */
  always @*
    case (n5071)
      7'b1000000: n5100 = 32'b00000000000000000000000000000000;
      7'b0100000: n5100 = 32'b00000000000000000000000000000000;
      7'b0010000: n5100 = 32'b00000000000000000000000000000000;
      7'b0001000: n5100 = n5033;
      7'b0000100: n5100 = 32'b00000000000000000000000000000000;
      7'b0000010: n5100 = 32'b00000000000000000000000000000000;
      7'b0000001: n5100 = n5033;
      default: n5100 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:512:21 */
  assign n5102 = n3785 == 3'b110;
  /*# engine.vhdl:526:44 */
  assign n5103 = instr[8:6]; // extract
  /*# engine.vhdl:526:30 */
  assign n5104 = {28'b0, n5103};  // uext
  /*# engine.vhdl:529:52 */
  assign n5105 = instr[0]; // extract
  /*# engine.vhdl:529:42 */
  assign n5137 = {n5105, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  /*# engine.vhdl:530:39 */
  assign n5138 = instr[1]; // extract
  /*# engine.vhdl:530:33 */
  assign n5140 = n5138 ? 32'b00000000000000000000000000000000 : n3768;
  /*# engine.vhdl:527:29 */
  assign n5142 = n5104 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:536:39 */
  assign n5143 = instr[0]; // extract
  /*# engine.vhdl:537:48 */
  assign n5145 = n5841[0]; // extract
  /*# engine.vhdl:227:20 */
  assign n5149 = n3617[131]; // extract
  /*# engine.vhdl:228:36 */
  assign n5150 = r[365]; // extract
  /*# engine.vhdl:228:30 */
  assign n5151 = n5145 ^ n5150;
  /*# engine.vhdl:228:23 */
  assign n5152 = ~n5151;
  /*# engine.vhdl:227:13 */
  assign n5153 = n5149 ? n5152 : n5145;
  /*# engine.vhdl:538:61 */
  assign n5154 = r[364]; // extract
  /*# engine.vhdl:538:57 */
  assign n5155 = n5153 == n5154;
  /*# engine.vhdl:538:48 */
  assign n5157 = n5155 ? 1'b1 : 1'b0;
  /*# engine.vhdl:540:50 */
  assign n5159 = r[364]; // extract
  /*# engine.vhdl:540:44 */
  assign n5160 = ~n5159;
  /*# engine.vhdl:212:20 */
  assign n5167 = n3617[131]; // extract
  /*# engine.vhdl:213:25 */
  assign n5168 = r[365]; // extract
  /*# engine.vhdl:213:34 */
  assign n5169 = ~n5160;
  /*# engine.vhdl:213:30 */
  assign n5170 = n5168 ^ n5169;
  /*# engine.vhdl:212:13 */
  assign n5171 = n5167 ? n5170 : n5160;
  /*# engine.vhdl:216:35 */
  assign n5172 = ~n5171;
  /*# engine.vhdl:217:13 */
  assign n5203 = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, n5172, n5171};
  /*# engine.vhdl:217:20 */
  assign n5205 = n3617[132]; // extract
  /*# engine.vhdl:218:32 */
  assign n5207 = n3617[9:5]; // extract
  /*# engine.vhdl:220:32 */
  assign n5211 = n3617[9:5]; // extract
  /*# engine.vhdl:217:13 */
  assign n5214 = n5205 ? n5207 : n5211;
  /*# engine.vhdl:217:13 */
  assign n5217 = n5205 ? 6'b000010 : 6'b000001;
  /*# engine.vhdl:536:33 */
  assign n5219 = n5143 ? n5157 : 1'b0;
  /*# engine.vhdl:536:33 */
  assign n5220 = n5143 ? n5145 : n5171;
  /*# engine.vhdl:536:33 */
  assign n5223 = n5143 ? 1'b0 : 1'b1;
  /*# engine.vhdl:536:33 */
  assign n5225 = n5143 ? 5'b00000 : n5214;
  /*# engine.vhdl:536:33 */
  assign n5227 = n5143 ? 6'b000000 : n5217;
  /*# engine.vhdl:536:33 */
  assign n5229 = n5143 ? 32'b00000000000000000000000000000000 : n5203;
  /*# engine.vhdl:536:33 */
  assign n5230 = n5143 ? n5153 : n5160;
  /*# engine.vhdl:175:20 */
  assign n5237 = n3617[133]; // extract
  /*# engine.vhdl:175:41 */
  assign n5238 = ~n5230;
  /*# engine.vhdl:175:34 */
  assign n5239 = n5238 & n5237;
  /*# engine.vhdl:175:13 */
  assign n5247 = n5239 ? 3'b000 : 3'b001;
  /*# engine.vhdl:533:29 */
  assign n5250 = n5104 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:546:39 */
  assign n5251 = instr[0]; // extract
  /*# engine.vhdl:547:48 */
  assign n5252 = r[37:6]; // extract
  /*# engine.vhdl:114:18 */
  assign n5253 = r[360:329]; // extract
  /*# engine.vhdl:546:33 */
  assign n5254 = n5251 ? n5252 : n5253;
  /*# engine.vhdl:549:39 */
  assign n5255 = instr[1]; // extract
  /*# engine.vhdl:550:46 */
  assign n5256 = r[360:329]; // extract
  /*# engine.vhdl:114:18 */
  assign n5257 = r[37:6]; // extract
  /*# engine.vhdl:549:33 */
  assign n5258 = n5255 ? n5256 : n5257;
  /*# engine.vhdl:552:39 */
  assign n5259 = instr[2]; // extract
  /*# engine.vhdl:552:33 */
  assign n5263 = {1'b1, 1'b1, 3'b000};
  /*# engine.vhdl:114:18 */
  assign n5264 = r[364:361]; // extract
  /*# engine.vhdl:114:18 */
  assign n5265 = {n3973, n5264};
  /*# engine.vhdl:552:33 */
  assign n5266 = n5259 ? n5263 : n5265;
  /*# engine.vhdl:545:29 */
  assign n5268 = n5104 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:526:25 */
  assign n5269 = {n5268, n5250, n5142};
  /*# engine.vhdl:114:18 */
  assign n5270 = r[37:6]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5271 = n5258;
      3'b010: n5271 = n5270;
      3'b001: n5271 = n5270;
      default: n5271 = n5270;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5272 = r[218]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5273 = n5272;
      3'b010: n5273 = n5219;
      3'b001: n5273 = n5272;
      default: n5273 = n5272;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5274 = n3774;
      3'b010: n5274 = n3774;
      3'b001: n5274 = n5137;
      default: n5274 = n3774;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5275 = n3768;
      3'b010: n5275 = n3768;
      3'b001: n5275 = n5140;
      default: n5275 = n3768;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5276 = r[360:329]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5277 = n5254;
      3'b010: n5277 = n5276;
      3'b001: n5277 = n5276;
      default: n5277 = n5276;
    endcase
  /*# engine.vhdl:552:33 */
  assign n5278 = n5266[2:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n5279 = r[363:361]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5280 = n5278;
      3'b010: n5280 = n5247;
      3'b001: n5280 = n5279;
      default: n5280 = n5279;
    endcase
  /*# engine.vhdl:552:33 */
  assign n5281 = n5266[3]; // extract
  /*# engine.vhdl:114:18 */
  assign n5282 = r[364]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5283 = n5281;
      3'b010: n5283 = n5230;
      3'b001: n5283 = n5282;
      default: n5283 = n5282;
    endcase
  /*# engine.vhdl:552:33 */
  assign n5284 = n5266[4]; // extract
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5285 = n5284;
      3'b010: n5285 = n5220;
      3'b001: n5285 = n3973;
      default: n5285 = n3973;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5287 = 1'b0;
      3'b010: n5287 = n5223;
      3'b001: n5287 = 1'b0;
      default: n5287 = 1'b0;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5289 = 5'b00000;
      3'b010: n5289 = n5225;
      3'b001: n5289 = 5'b00000;
      default: n5289 = 5'b00000;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5291 = 6'b000000;
      3'b010: n5291 = n5227;
      3'b001: n5291 = 6'b000000;
      default: n5291 = 6'b000000;
    endcase
  /*# engine.vhdl:526:25 */
  always @*
    case (n5269)
      3'b100: n5293 = 32'b00000000000000000000000000000000;
      3'b010: n5293 = n5229;
      3'b001: n5293 = 32'b00000000000000000000000000000000;
      default: n5293 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:339:17 */
  assign n5295 = {n5102, n5031, n4891, n4731, n4514, n4421, n4351};
  /*# engine.vhdl:114:18 */
  assign n5296 = r[37:6]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5297 = n5073;
      7'b0100000: n5297 = n5000;
      7'b0010000: n5297 = n5296;
      7'b0001000: n5297 = n4698;
      7'b0000100: n5297 = n5296;
      7'b0000010: n5297 = n5296;
      7'b0000001: n5297 = n4343;
      default: n5297 = n5271;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5298 = r[69:38]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5299 = n5075;
      7'b0100000: n5299 = n5002;
      7'b0010000: n5299 = n5298;
      7'b0001000: n5299 = n4700;
      7'b0000100: n5299 = n5298;
      7'b0000010: n5299 = n5298;
      7'b0000001: n5299 = n4345;
      default: n5299 = n5298;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5300 = r[101:70]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5301 = n5300;
      7'b0100000: n5301 = n5004;
      7'b0010000: n5301 = n4866;
      7'b0001000: n5301 = n4702;
      7'b0000100: n5301 = n4432;
      7'b0000010: n5301 = n5300;
      7'b0000001: n5301 = n5300;
      default: n5301 = n5300;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5302 = r[133:102]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5303 = n5302;
      7'b0100000: n5303 = n5006;
      7'b0010000: n5303 = n4868;
      7'b0001000: n5303 = n4137;
      7'b0000100: n5303 = n5302;
      7'b0000010: n5303 = n5302;
      7'b0000001: n5303 = n5302;
      default: n5303 = n5302;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5304 = r[139:134]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5305 = n5304;
      7'b0100000: n5305 = n5008;
      7'b0010000: n5305 = n4870;
      7'b0001000: n5305 = n4704;
      7'b0000100: n5305 = n4512;
      7'b0000010: n5305 = n5304;
      7'b0000001: n5305 = n5304;
      default: n5305 = n5304;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5306 = r[145:140]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5307 = n5306;
      7'b0100000: n5307 = n5010;
      7'b0010000: n5307 = n4872;
      7'b0001000: n5307 = n4531;
      7'b0000100: n5307 = n5306;
      7'b0000010: n5307 = n5306;
      7'b0000001: n5307 = n5306;
      default: n5307 = n5306;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5308 = r[177:146]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5309 = n5308;
      7'b0100000: n5309 = n5012;
      7'b0010000: n5309 = n5308;
      7'b0001000: n5309 = n4706;
      7'b0000100: n5309 = n5308;
      7'b0000010: n5309 = n5308;
      7'b0000001: n5309 = n5308;
      default: n5309 = n5308;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5310 = r[197:178]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5311 = n5077;
      7'b0100000: n5311 = n5014;
      7'b0010000: n5311 = n5310;
      7'b0001000: n5311 = n5310;
      7'b0000100: n5311 = n5310;
      7'b0000010: n5311 = n5310;
      7'b0000001: n5311 = n5310;
      default: n5311 = n5310;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5312 = r[217:198]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5313 = n5079;
      7'b0100000: n5313 = n5016;
      7'b0010000: n5313 = n5312;
      7'b0001000: n5313 = n5312;
      7'b0000100: n5313 = n5312;
      7'b0000010: n5313 = n5312;
      7'b0000001: n5313 = n5312;
      default: n5313 = n5312;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5314 = r[218]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5315 = n5081;
      7'b0100000: n5315 = n4971;
      7'b0010000: n5315 = n4874;
      7'b0001000: n5315 = n4708;
      7'b0000100: n5315 = n4494;
      7'b0000010: n5315 = n5314;
      7'b0000001: n5315 = n4347;
      default: n5315 = n5273;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5316 = r[223]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5317 = n5316;
      7'b0100000: n5317 = n5316;
      7'b0010000: n5317 = n4876;
      7'b0001000: n5317 = n5316;
      7'b0000100: n5317 = n5316;
      7'b0000010: n5317 = n5316;
      7'b0000001: n5317 = n5316;
      default: n5317 = n5316;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5318 = n3774;
      7'b0100000: n5318 = n3774;
      7'b0010000: n5318 = n3774;
      7'b0001000: n5318 = n3774;
      7'b0000100: n5318 = n3774;
      7'b0000010: n5318 = n3774;
      7'b0000001: n5318 = n3774;
      default: n5318 = n5274;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5319 = r[261:256]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5320 = n5083;
      7'b0100000: n5320 = n5319;
      7'b0010000: n5320 = n5319;
      7'b0001000: n5320 = n5319;
      7'b0000100: n5320 = n5319;
      7'b0000010: n5320 = n5319;
      7'b0000001: n5320 = n5319;
      default: n5320 = n5319;
    endcase
  /*# engine.vhdl:114:18 */
  assign n5321 = r[263:262]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5322 = n5085;
      7'b0100000: n5322 = n5321;
      7'b0010000: n5322 = n5321;
      7'b0001000: n5322 = n5321;
      7'b0000100: n5322 = n5321;
      7'b0000010: n5322 = n5321;
      7'b0000001: n5322 = n5321;
      default: n5322 = n5321;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5323 = n5086;
      7'b0100000: n5323 = n4929;
      7'b0010000: n5323 = n3722;
      7'b0001000: n5323 = n3722;
      7'b0000100: n5323 = n4427;
      7'b0000010: n5323 = n3722;
      7'b0000001: n5323 = n3722;
      default: n5323 = n3722;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5324 = n3768;
      7'b0100000: n5324 = n3768;
      7'b0010000: n5324 = n3768;
      7'b0001000: n5324 = n3768;
      7'b0000100: n5324 = n3768;
      7'b0000010: n5324 = n3768;
      7'b0000001: n5324 = n3768;
      default: n5324 = n5275;
    endcase
  /*# engine.vhdl:386:25 */
  assign n5325 = n4499[31:0]; // extract
  /*# engine.vhdl:405:25 */
  assign n5326 = n4711[31:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n5327 = r[360:329]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5328 = n5327;
      7'b0100000: n5328 = n5327;
      7'b0010000: n5328 = n5327;
      7'b0001000: n5328 = n5326;
      7'b0000100: n5328 = n5325;
      7'b0000010: n5328 = n5327;
      7'b0000001: n5328 = n5327;
      default: n5328 = n5277;
    endcase
  /*# engine.vhdl:386:25 */
  assign n5329 = n4499[34:32]; // extract
  /*# engine.vhdl:405:25 */
  assign n5330 = n4711[34:32]; // extract
  /*# engine.vhdl:114:18 */
  assign n5331 = r[363:361]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5332 = n5331;
      7'b0100000: n5332 = n5331;
      7'b0010000: n5332 = n5331;
      7'b0001000: n5332 = n5330;
      7'b0000100: n5332 = n5329;
      7'b0000010: n5332 = n5331;
      7'b0000001: n5332 = n5331;
      default: n5332 = n5280;
    endcase
  /*# engine.vhdl:386:25 */
  assign n5333 = n4499[35]; // extract
  /*# engine.vhdl:405:25 */
  assign n5334 = n4711[35]; // extract
  /*# engine.vhdl:114:18 */
  assign n5335 = r[364]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5336 = n5335;
      7'b0100000: n5336 = n5335;
      7'b0010000: n5336 = n5335;
      7'b0001000: n5336 = n5334;
      7'b0000100: n5336 = n5333;
      7'b0000010: n5336 = n5335;
      7'b0000001: n5336 = n5335;
      default: n5336 = n5283;
    endcase
  /*# engine.vhdl:405:25 */
  assign n5337 = n4711[36]; // extract
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5338 = n3973;
      7'b0100000: n5338 = n3973;
      7'b0010000: n5338 = n3973;
      7'b0001000: n5338 = n5337;
      7'b0000100: n5338 = n3973;
      7'b0000010: n5338 = n3973;
      7'b0000001: n5338 = n3973;
      default: n5338 = n5285;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5339 = n4296;
      7'b0100000: n5339 = n5017;
      7'b0010000: n5339 = n4296;
      7'b0001000: n5339 = n4712;
      7'b0000100: n5339 = n4296;
      7'b0000010: n5339 = n4296;
      7'b0000001: n5339 = n4297;
      default: n5339 = n4296;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5341 = 1'b0;
      7'b0100000: n5341 = n5020;
      7'b0010000: n5341 = 1'b0;
      7'b0001000: n5341 = n4715;
      7'b0000100: n5341 = 1'b0;
      7'b0000010: n5341 = 1'b0;
      7'b0000001: n5341 = n4349;
      default: n5341 = 1'b0;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5344 = 1'b0;
      7'b0100000: n5344 = 1'b0;
      7'b0010000: n5344 = n4878;
      7'b0001000: n5344 = 1'b0;
      7'b0000100: n5344 = 1'b0;
      7'b0000010: n5344 = n4419;
      7'b0000001: n5344 = 1'b0;
      default: n5344 = 1'b0;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5351 = 8'b00000000;
      7'b0100000: n5351 = 8'b00000000;
      7'b0010000: n5351 = n4880;
      7'b0001000: n5351 = 8'b00000000;
      7'b0000100: n5351 = 8'b00000000;
      7'b0000010: n5351 = 8'b00000000;
      7'b0000001: n5351 = 8'b00000000;
      default: n5351 = 8'b00000000;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5353 = 8'b00000000;
      7'b0100000: n5353 = 8'b00000000;
      7'b0010000: n5353 = n4882;
      7'b0001000: n5353 = 8'b00000000;
      7'b0000100: n5353 = 8'b00000000;
      7'b0000010: n5353 = n4417;
      7'b0000001: n5353 = 8'b00000000;
      default: n5353 = 8'b00000000;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5355 = 1'b0;
      7'b0100000: n5355 = 1'b0;
      7'b0010000: n5355 = n4884;
      7'b0001000: n5355 = 1'b0;
      7'b0000100: n5355 = 1'b0;
      7'b0000010: n5355 = 1'b0;
      7'b0000001: n5355 = 1'b0;
      default: n5355 = 1'b0;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5357 = 1'b0;
      7'b0100000: n5357 = 1'b0;
      7'b0010000: n5357 = n4886;
      7'b0001000: n5357 = 1'b0;
      7'b0000100: n5357 = 1'b0;
      7'b0000010: n5357 = 1'b0;
      7'b0000001: n5357 = 1'b0;
      default: n5357 = 1'b0;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5359 = 32'b00000000000000000000000000000000;
      7'b0100000: n5359 = 32'b00000000000000000000000000000000;
      7'b0010000: n5359 = n4888;
      7'b0001000: n5359 = 32'b00000000000000000000000000000000;
      7'b0000100: n5359 = 32'b00000000000000000000000000000000;
      7'b0000010: n5359 = 32'b00000000000000000000000000000000;
      7'b0000001: n5359 = 32'b00000000000000000000000000000000;
      default: n5359 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5366 = n5090;
      7'b0100000: n5366 = n5023;
      7'b0010000: n5366 = 1'b0;
      7'b0001000: n5366 = n4719;
      7'b0000100: n5366 = 1'b0;
      7'b0000010: n5366 = 1'b0;
      7'b0000001: n5366 = 1'b0;
      default: n5366 = n5287;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5369 = n5094;
      7'b0100000: n5369 = 1'b0;
      7'b0010000: n5369 = 1'b0;
      7'b0001000: n5369 = n4723;
      7'b0000100: n5369 = 1'b0;
      7'b0000010: n5369 = 1'b0;
      7'b0000001: n5369 = 1'b0;
      default: n5369 = 1'b0;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5371 = n5096;
      7'b0100000: n5371 = n5025;
      7'b0010000: n5371 = 5'b00000;
      7'b0001000: n5371 = n4725;
      7'b0000100: n5371 = 5'b00000;
      7'b0000010: n5371 = 5'b00000;
      7'b0000001: n5371 = 5'b00000;
      default: n5371 = n5289;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5373 = n5098;
      7'b0100000: n5373 = n5027;
      7'b0010000: n5373 = 6'b000000;
      7'b0001000: n5373 = n4727;
      7'b0000100: n5373 = 6'b000000;
      7'b0000010: n5373 = 6'b000000;
      7'b0000001: n5373 = 6'b000000;
      default: n5373 = n5291;
    endcase
  /*# engine.vhdl:339:17 */
  always @*
    case (n5295)
      7'b1000000: n5375 = n5100;
      7'b0100000: n5375 = n5029;
      7'b0010000: n5375 = 32'b00000000000000000000000000000000;
      7'b0001000: n5375 = n4729;
      7'b0000100: n5375 = 32'b00000000000000000000000000000000;
      7'b0000010: n5375 = 32'b00000000000000000000000000000000;
      7'b0000001: n5375 = 32'b00000000000000000000000000000000;
      default: n5375 = n5293;
    endcase
  /*# engine.vhdl:561:46 */
  assign n5378 = {25'b0, n5373};  // uext
  /*# engine.vhdl:95:18 */
  assign n5384 = {1'b0, n5378};  // uext
  /*# engine.vhdl:95:18 */
  assign n5386 = $signed(n5384) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n5387 = {1'b0, n5378};  // uext
  /*# engine.vhdl:97:21 */
  assign n5389 = $signed(n5387) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n5391 = 32'b00000000000000000000000000000001 << n5378;
  /*# engine.vhdl:98:56 */
  assign n5393 = n5391 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n5395 = n5389 ? n5393 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n5397 = n5386 ? 32'b11111111111111111111111111111111 : n5395;
  /*# engine.vhdl:101:35 */
  assign n5399 = {26'b0, n5371};  // uext
  /*# engine.vhdl:562:46 */
  assign n5402 = {25'b0, n5373};  // uext
  /*# engine.vhdl:95:18 */
  assign n5408 = {1'b0, n5402};  // uext
  /*# engine.vhdl:95:18 */
  assign n5410 = $signed(n5408) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n5411 = {1'b0, n5402};  // uext
  /*# engine.vhdl:97:21 */
  assign n5413 = $signed(n5411) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n5415 = 32'b00000000000000000000000000000001 << n5402;
  /*# engine.vhdl:98:56 */
  assign n5417 = n5415 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n5419 = n5413 ? n5417 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n5421 = n5410 ? 32'b11111111111111111111111111111111 : n5419;
  /*# engine.vhdl:103:30 */
  assign n5423 = n5375 & n5421;
  /*# engine.vhdl:103:37 */
  assign n5424 = {26'b0, n5371};  // uext
  /*# engine.vhdl:564:58 */
  assign n5427 = {25'b0, n5373};  // uext
  /*# engine.vhdl:95:18 */
  assign n5433 = {1'b0, n5427};  // uext
  /*# engine.vhdl:95:18 */
  assign n5435 = $signed(n5433) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n5436 = {1'b0, n5427};  // uext
  /*# engine.vhdl:97:21 */
  assign n5438 = $signed(n5436) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n5440 = 32'b00000000000000000000000000000001 << n5427;
  /*# engine.vhdl:98:56 */
  assign n5442 = n5440 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n5444 = n5438 ? n5442 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n5446 = n5435 ? 32'b11111111111111111111111111111111 : n5444;
  /*# engine.vhdl:101:35 */
  assign n5448 = {26'b0, n5371};  // uext
  /*# engine.vhdl:564:39 */
  assign n5450 = ~n5966;
  /*# engine.vhdl:564:35 */
  assign n5451 = n3896 & n5450;
  /*# engine.vhdl:565:49 */
  assign n5453 = {25'b0, n5373};  // uext
  /*# engine.vhdl:95:18 */
  assign n5459 = {1'b0, n5453};  // uext
  /*# engine.vhdl:95:18 */
  assign n5461 = $signed(n5459) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n5462 = {1'b0, n5453};  // uext
  /*# engine.vhdl:97:21 */
  assign n5464 = $signed(n5462) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n5466 = 32'b00000000000000000000000000000001 << n5453;
  /*# engine.vhdl:98:56 */
  assign n5468 = n5466 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n5470 = n5464 ? n5468 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n5472 = n5461 ? 32'b11111111111111111111111111111111 : n5470;
  /*# engine.vhdl:103:30 */
  assign n5474 = n5375 & n5472;
  /*# engine.vhdl:103:37 */
  assign n5475 = {26'b0, n5371};  // uext
  /*# engine.vhdl:565:31 */
  assign n5477 = n5451 | n5971;
  /*# engine.vhdl:566:52 */
  assign n5479 = {25'b0, n5373};  // uext
  /*# engine.vhdl:95:18 */
  assign n5485 = {1'b0, n5479};  // uext
  /*# engine.vhdl:95:18 */
  assign n5487 = $signed(n5485) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:97:21 */
  assign n5488 = {1'b0, n5479};  // uext
  /*# engine.vhdl:97:21 */
  assign n5490 = $signed(n5488) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:98:18 */
  assign n5492 = 32'b00000000000000000000000000000001 << n5479;
  /*# engine.vhdl:98:56 */
  assign n5494 = n5492 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:97:9 */
  assign n5496 = n5490 ? n5494 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:95:9 */
  assign n5498 = n5487 ? 32'b11111111111111111111111111111111 : n5496;
  /*# engine.vhdl:101:35 */
  assign n5500 = {26'b0, n5371};  // uext
  /*# engine.vhdl:566:34 */
  assign n5502 = n3894 | n5976;
  /*# engine.vhdl:560:21 */
  assign n5503 = n5369 ? n3894 : n5502;
  /*# engine.vhdl:560:21 */
  assign n5504 = n5369 ? n3896 : n5477;
  /*# engine.vhdl:560:21 */
  assign n5506 = n5369 ? n5956 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:560:21 */
  assign n5508 = n5369 ? n5961 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:559:17 */
  assign n5509 = n5366 ? n5503 : n3894;
  /*# engine.vhdl:559:17 */
  assign n5510 = n5366 ? n5504 : n3896;
  /*# engine.vhdl:559:17 */
  assign n5512 = n5366 ? n5506 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:559:17 */
  assign n5514 = n5366 ? n5508 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:571:26 */
  assign n5515 = r[197:178]; // extract
  /*# engine.vhdl:571:31 */
  assign n5516 = {11'b0, n5515};  // uext
  /*# engine.vhdl:571:31 */
  assign n5518 = n5516 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:572:39 */
  assign n5519 = r[217:198]; // extract
  /*# engine.vhdl:572:46 */
  assign n5521 = n5519 + 20'b00000000000000000001;
  /*# engine.vhdl:573:30 */
  assign n5522 = r[217:198]; // extract
  /*# engine.vhdl:573:37 */
  assign n5524 = n5522 + 20'b00000000000000000001;
  /*# engine.vhdl:573:46 */
  assign n5525 = r[197:178]; // extract
  /*# engine.vhdl:573:41 */
  assign n5526 = $unsigned(n5524) >= $unsigned(n5525);
  /*# engine.vhdl:577:59 */
  assign n5530 = r[5:0]; // extract
  /*# engine.vhdl:577:69 */
  assign n5531 = n3617[45:40]; // extract
  /*# engine.vhdl:577:62 */
  assign n5532 = n5530 != n5531;
  /*# engine.vhdl:577:45 */
  assign n5533 = r[5:0]; // extract
  /*# engine.vhdl:577:48 */
  assign n5535 = n5533 + 6'b000001;
  /*# engine.vhdl:577:52 */
  assign n5536 = n5532 ? n5535 : n5537;
  /*# engine.vhdl:577:87 */
  assign n5537 = n3617[51:46]; // extract
  /*# engine.vhdl:573:25 */
  assign n5538 = {1'b1, 20'b00000000000000000000};
  /*# engine.vhdl:114:18 */
  assign n5539 = r[5:0]; // extract
  /*# engine.vhdl:571:21 */
  assign n5540 = n5545 ? n5536 : n5539;
  /*# engine.vhdl:114:18 */
  assign n5541 = {n5315, n5521};
  /*# engine.vhdl:573:25 */
  assign n5542 = n5526 ? n5538 : n5541;
  /*# engine.vhdl:570:17 */
  assign n5543 = n5566 ? 1'b0 : n5317;
  /*# engine.vhdl:571:21 */
  assign n5545 = n5526 & n5518;
  /*# engine.vhdl:114:18 */
  assign n5546 = {n5315, n5313};
  /*# engine.vhdl:571:21 */
  assign n5547 = n5518 ? n5542 : n5546;
  /*# engine.vhdl:571:21 */
  assign n5548 = n5526 & n5518;
  /*# engine.vhdl:584:29 */
  assign n5550 = r[5:0]; // extract
  /*# engine.vhdl:584:38 */
  assign n5551 = n3617[45:40]; // extract
  /*# engine.vhdl:584:32 */
  assign n5552 = n5550 == n5551;
  /*# engine.vhdl:585:37 */
  assign n5553 = n3617[51:46]; // extract
  /*# engine.vhdl:587:35 */
  assign n5554 = r[5:0]; // extract
  /*# engine.vhdl:587:38 */
  assign n5556 = n5554 + 6'b000001;
  /*# engine.vhdl:584:21 */
  assign n5557 = n5552 ? n5553 : n5556;
  /*# engine.vhdl:582:21 */
  assign n5558 = n5341 ? n5339 : n5557;
  /*# engine.vhdl:570:17 */
  assign n5559 = n5344 ? n5540 : n5558;
  /*# engine.vhdl:571:21 */
  assign n5560 = n5547[19:0]; // extract
  /*# engine.vhdl:570:17 */
  assign n5561 = n5344 ? n5560 : 20'b00000000000000000000;
  /*# engine.vhdl:571:21 */
  assign n5562 = n5547[20]; // extract
  /*# engine.vhdl:570:17 */
  assign n5563 = n5344 ? n5562 : n5315;
  /*# engine.vhdl:114:18 */
  assign n5564 = r[222:219]; // extract
  /*# engine.vhdl:570:17 */
  assign n5565 = n5344 ? n5564 : n3808;
  /*# engine.vhdl:570:17 */
  assign n5566 = n5548 & n5344;
  /*# engine.vhdl:292:13 */
  assign n5567 = {n5322, n5320, n5318, n5543, n5565, n5563, n5561, n5311, n5309, n5307, n5305, n5303, n5301, n5299, n5297, n5559};
  /*# engine.vhdl:292:13 */
  assign n5568 = {n5338, n5336, n5332, n5328, n5324, n5323};
  /*# engine.vhdl:292:13 */
  assign n5569 = n5567[218:0]; // extract
  /*# engine.vhdl:114:18 */
  assign n5570 = r[218:0]; // extract
  /*# engine.vhdl:292:13 */
  assign n5571 = n3792 ? n5570 : n5569;
  /*# engine.vhdl:292:13 */
  assign n5572 = n5567[222:219]; // extract
  /*# engine.vhdl:292:13 */
  assign n5573 = n3792 ? n3795 : n5572;
  /*# engine.vhdl:292:13 */
  assign n5574 = n5567[263:223]; // extract
  /*# engine.vhdl:114:18 */
  assign n5575 = r[223]; // extract
  /*# engine.vhdl:114:18 */
  assign n5576 = {n3777, n3774, n5575};
  /*# engine.vhdl:292:13 */
  assign n5577 = n3792 ? n5576 : n5574;
  /*# engine.vhdl:114:18 */
  assign n5578 = r[365:329]; // extract
  /*# engine.vhdl:114:18 */
  assign n5579 = {n5578, n3768, n3722};
  /*# engine.vhdl:292:13 */
  assign n5580 = n3792 ? n5579 : n5568;
  /*# engine.vhdl:292:13 */
  assign n5596 = n3792 ? 32'b00000000000000000000000000000000 : n5509;
  /*# engine.vhdl:292:13 */
  assign n5598 = n3792 ? 32'b00000000000000000000000000000000 : n5510;
  /*# engine.vhdl:292:13 */
  assign n5600 = n3792 ? 32'b00000000000000000000000000000000 : n5512;
  /*# engine.vhdl:292:13 */
  assign n5602 = n3792 ? 32'b00000000000000000000000000000000 : n5514;
  /*# engine.vhdl:292:13 */
  assign n5604 = n3792 ? 8'b00000000 : n5351;
  /*# engine.vhdl:292:13 */
  assign n5606 = n3792 ? 8'b00000000 : n5353;
  /*# engine.vhdl:292:13 */
  assign n5608 = n3792 ? 1'b0 : n5355;
  /*# engine.vhdl:292:13 */
  assign n5610 = n3792 ? 1'b0 : n5357;
  /*# engine.vhdl:292:13 */
  assign n5612 = n3792 ? 32'b00000000000000000000000000000000 : n5359;
  /*# engine.vhdl:291:9 */
  assign n5637 = {n5577, n5573, n5571};
  /*# engine.vhdl:114:18 */
  assign n5638 = {n3777, n3774, n3778};
  /*# engine.vhdl:291:9 */
  assign n5639 = enable ? n5637 : n5638;
  /*# engine.vhdl:114:18 */
  assign n5640 = r[365:329]; // extract
  /*# engine.vhdl:114:18 */
  assign n5641 = {n5640, n3768, n3722};
  /*# engine.vhdl:291:9 */
  assign n5642 = enable ? n5580 : n5641;
  /*# engine.vhdl:291:9 */
  assign n5659 = enable ? n5596 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:291:9 */
  assign n5662 = enable ? n5598 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:291:9 */
  assign n5665 = enable ? n5600 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:291:9 */
  assign n5668 = enable ? n5602 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:291:9 */
  assign n5671 = enable ? n5604 : 8'b00000000;
  /*# engine.vhdl:291:9 */
  assign n5674 = enable ? n5606 : 8'b00000000;
  /*# engine.vhdl:291:9 */
  assign n5677 = enable ? n5608 : 1'b0;
  /*# engine.vhdl:291:9 */
  assign n5680 = enable ? n5610 : 1'b0;
  /*# engine.vhdl:291:9 */
  assign n5683 = enable ? n5612 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:598:32 */
  assign n5713 = r[397:366]; // extract
  /*# engine.vhdl:600:25 */
  assign n5714 = r[496:494]; // extract
  /*# engine.vhdl:600:30 */
  assign n5716 = n5714 - 3'b001;
  /*# engine.vhdl:114:18 */
  assign n5717 = r[429:398]; // extract
  /*# engine.vhdl:596:9 */
  assign n5718 = n5677 ? n5713 : n5717;
  /*# engine.vhdl:114:18 */
  assign n5719 = r[496:494]; // extract
  /*# engine.vhdl:596:9 */
  assign n5720 = n5677 ? n5716 : n5719;
  /*# engine.vhdl:114:18 */
  assign n5722 = r[397:366]; // extract
  /*# engine.vhdl:114:18 */
  assign n5723 = r[499:497]; // extract
  /*# engine.vhdl:114:18 */
  assign n5724 = r[493:430]; // extract
  /*# engine.vhdl:114:18 */
  assign n5725 = {n5723, n5720, n5724, n5718, n5722, n5642, n3723, n5639};
  /*# engine.vhdl:602:32 */
  assign n5726 = n5725[496:494]; // extract
  /*# engine.vhdl:602:37 */
  assign n5727 = {28'b0, n5726};  // uext
  /*# engine.vhdl:602:37 */
  assign n5729 = $unsigned(n5727) < $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:602:26 */
  assign n5730 = n5729 & tx_push;
  /*# engine.vhdl:114:18 */
  assign n5731 = {n5723, n5720, n5724, n5718, n5722, n5642, n3723, n5639};
  /*# engine.vhdl:603:31 */
  assign n5732 = n5731[496:494]; // extract
  /*# engine.vhdl:603:18 */
  assign n5734 = n5732[0];  // trunc
  /*# engine.vhdl:603:18 */
  assign n5736 = 1'b1 - n5734;
  /*# engine.vhdl:114:18 */
  assign n5738 = {n5718, n5722};
  /*# engine.vhdl:114:18 */
  assign n5740 = {n5723, n5720, n5724, n5983, n5642, n3723, n5639};
  /*# engine.vhdl:604:25 */
  assign n5741 = n5740[496:494]; // extract
  /*# engine.vhdl:604:30 */
  assign n5743 = n5741 + 3'b001;
  /*# engine.vhdl:114:18 */
  assign n5744 = {n5718, n5722};
  /*# engine.vhdl:602:9 */
  assign n5745 = n5730 ? n5983 : n5744;
  /*# engine.vhdl:602:9 */
  assign n5746 = n5730 ? n5743 : n5720;
  /*# engine.vhdl:606:31 */
  assign n5747 = r[499:497]; // extract
  /*# engine.vhdl:606:36 */
  assign n5748 = {28'b0, n5747};  // uext
  /*# engine.vhdl:606:36 */
  assign n5750 = n5748 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:606:25 */
  assign n5751 = n5750 & rx_pop;
  /*# engine.vhdl:608:32 */
  assign n5752 = r[461:430]; // extract
  /*# engine.vhdl:610:25 */
  assign n5753 = r[499:497]; // extract
  /*# engine.vhdl:610:30 */
  assign n5755 = n5753 - 3'b001;
  /*# engine.vhdl:114:18 */
  assign n5756 = r[493:462]; // extract
  /*# engine.vhdl:606:9 */
  assign n5757 = n5751 ? n5752 : n5756;
  /*# engine.vhdl:606:9 */
  assign n5758 = n5751 ? n5755 : n5723;
  /*# engine.vhdl:114:18 */
  assign n5759 = r[461:430]; // extract
  /*# engine.vhdl:114:18 */
  assign n5760 = {n5758, n5746, n5757, n5759, n5745, n5642, n3723, n5639};
  /*# engine.vhdl:613:31 */
  assign n5761 = n5760[499:497]; // extract
  /*# engine.vhdl:613:18 */
  assign n5763 = n5761[0];  // trunc
  /*# engine.vhdl:613:18 */
  assign n5765 = 1'b1 - n5763;
  /*# engine.vhdl:114:18 */
  assign n5767 = {n5757, n5759};
  /*# engine.vhdl:114:18 */
  assign n5769 = {n5758, n5746, n5990, n5745, n5642, n3723, n5639};
  /*# engine.vhdl:614:25 */
  assign n5770 = n5769[499:497]; // extract
  /*# engine.vhdl:614:30 */
  assign n5772 = n5770 + 3'b001;
  /*# engine.vhdl:114:18 */
  assign n5773 = {n5757, n5759};
  /*# engine.vhdl:612:9 */
  assign n5774 = n5680 ? n5990 : n5773;
  /*# engine.vhdl:612:9 */
  assign n5775 = n5680 ? n5772 : n5758;
  /*# engine.vhdl:620:23 */
  assign n5778 = r[429:366]; // extract
  /*# engine.vhdl:114:18 */
  assign n5780 = n5776[365:6]; // extract
  /*# engine.vhdl:620:39 */
  assign n5781 = r[496:494]; // extract
  /*# engine.vhdl:621:23 */
  assign n5784 = r[493:430]; // extract
  /*# engine.vhdl:621:39 */
  assign n5785 = r[499:497]; // extract
  /*# engine.vhdl:617:9 */
  assign n5786 = {n5785, n5781, n5784, n5778, n5780, start_pc};
  /*# engine.vhdl:114:18 */
  assign n5787 = {n5775, n5746, n5774, n5745, n5642, n3723, n5639};
  /*# engine.vhdl:617:9 */
  assign n5788 = restart ? n5786 : n5787;
  /*# engine.vhdl:641:18 */
  assign n5798 = ~rst_n;
  /*# engine.vhdl:643:9 */
  always @(posedge clk or posedge n5798)
    if (n5798)
      n5804 <= 500'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    else
      n5804 <= rin;
  /*# engine.vhdl:258:39 */
  assign n5805 = vis[n3690 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:258:50 */
  assign n5806 = prev[n3690 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:259:24 */
  assign n5807 = vis[n3690 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:259:62 */
  assign n5808 = vis[n3690 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:304:39 */
  assign n5809 = n3813[n3822 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:305:21 */
  assign n5810 = n3826[1]; // extract
  /*# engine.vhdl:305:21 */
  assign n5811 = ~n5810;
  /*# engine.vhdl:305:21 */
  assign n5812 = n3826[0]; // extract
  /*# engine.vhdl:305:21 */
  assign n5813 = ~n5812;
  /*# engine.vhdl:305:21 */
  assign n5814 = n5811 & n5813;
  /*# engine.vhdl:305:21 */
  assign n5815 = n5811 & n5812;
  /*# engine.vhdl:305:21 */
  assign n5816 = n5810 & n5813;
  /*# engine.vhdl:305:21 */
  assign n5817 = n5810 & n5812;
  /*# engine.vhdl:305:21 */
  assign n5818 = n3813[0]; // extract
  /*# engine.vhdl:305:21 */
  assign n5819 = n5814 ? 1'b0 : n5818;
  /*# engine.vhdl:305:21 */
  assign n5820 = n3813[1]; // extract
  /*# engine.vhdl:305:21 */
  assign n5821 = n5815 ? 1'b0 : n5820;
  /*# engine.vhdl:305:21 */
  assign n5822 = n3813[2]; // extract
  /*# engine.vhdl:305:21 */
  assign n5823 = n5816 ? 1'b0 : n5822;
  /*# engine.vhdl:305:21 */
  assign n5824 = n3813[3]; // extract
  /*# engine.vhdl:305:21 */
  assign n5825 = n5817 ? 1'b0 : n5824;
  /*# engine.vhdl:305:21 */
  assign n5826 = {n5825, n5823, n5821, n5819};
  /*# engine.vhdl:101:20 */
  assign n5827 = n3861 << n3863;
  /*# engine.vhdl:101:20 */
  assign n5829 = 5'b00000 - n3839;
  /*# engine.vhdl:101:20 */
  assign n5830 = n3861 >> n5829;
  /*# engine.vhdl:101:20 */
  assign n5831 = n5827 | n5830;
  /*# engine.vhdl:103:16 */
  assign n5832 = n3890 << n3891;
  /*# engine.vhdl:103:16 */
  assign n5834 = 5'b00000 - n3866;
  /*# engine.vhdl:103:16 */
  assign n5835 = n3890 >> n5834;
  /*# engine.vhdl:103:16 */
  assign n5836 = n5832 | n5835;
  /*# engine.vhdl:312:26 */
  assign n5837 = vis >> n3898;
  /*# engine.vhdl:312:26 */
  assign n5839 = 5'b00000 - n3897;
  /*# engine.vhdl:312:26 */
  assign n5840 = vis << n5839;
  /*# engine.vhdl:312:26 */
  assign n5841 = n5837 | n5840;
  /*# engine.vhdl:349:51 */
  assign n5842 = vis[n4333 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:356:49 */
  assign n5843 = vis[n4356 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:357:49 */
  assign n5844 = n5841[n4364 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:359:46 */
  assign n5845 = irq_in[n4352 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:361:37 */
  assign n5846 = n4352[2]; // extract
  /*# engine.vhdl:361:37 */
  assign n5847 = ~n5846;
  /*# engine.vhdl:361:37 */
  assign n5848 = n4352[1]; // extract
  /*# engine.vhdl:361:37 */
  assign n5849 = ~n5848;
  /*# engine.vhdl:361:37 */
  assign n5850 = n5847 & n5849;
  /*# engine.vhdl:361:37 */
  assign n5851 = n5847 & n5848;
  /*# engine.vhdl:361:37 */
  assign n5852 = n5846 & n5849;
  /*# engine.vhdl:361:37 */
  assign n5853 = n5846 & n5848;
  /*# engine.vhdl:361:37 */
  assign n5854 = n4352[0]; // extract
  /*# engine.vhdl:361:37 */
  assign n5855 = ~n5854;
  /*# engine.vhdl:361:37 */
  assign n5856 = n5850 & n5855;
  /*# engine.vhdl:361:37 */
  assign n5857 = n5850 & n5854;
  /*# engine.vhdl:361:37 */
  assign n5858 = n5851 & n5855;
  /*# engine.vhdl:361:37 */
  assign n5859 = n5851 & n5854;
  /*# engine.vhdl:361:37 */
  assign n5860 = n5852 & n5855;
  /*# engine.vhdl:361:37 */
  assign n5861 = n5852 & n5854;
  /*# engine.vhdl:361:37 */
  assign n5862 = n5853 & n5855;
  /*# engine.vhdl:361:37 */
  assign n5863 = n5853 & n5854;
  /*# engine.vhdl:361:37 */
  assign n5864 = n4379[0]; // extract
  /*# engine.vhdl:361:37 */
  assign n5865 = n5856 ? 1'b1 : n5864;
  /*# engine.vhdl:361:37 */
  assign n5866 = n4379[1]; // extract
  /*# engine.vhdl:361:37 */
  assign n5867 = n5857 ? 1'b1 : n5866;
  /*# engine.vhdl:361:37 */
  assign n5868 = n4379[2]; // extract
  /*# engine.vhdl:361:37 */
  assign n5869 = n5858 ? 1'b1 : n5868;
  /*# engine.vhdl:361:37 */
  assign n5870 = n4379[3]; // extract
  /*# engine.vhdl:361:37 */
  assign n5871 = n5859 ? 1'b1 : n5870;
  /*# engine.vhdl:361:37 */
  assign n5872 = n4379[4]; // extract
  /*# engine.vhdl:361:37 */
  assign n5873 = n5860 ? 1'b1 : n5872;
  /*# engine.vhdl:361:37 */
  assign n5874 = n4379[5]; // extract
  /*# engine.vhdl:361:37 */
  assign n5875 = n5861 ? 1'b1 : n5874;
  /*# engine.vhdl:361:37 */
  assign n5876 = n4379[6]; // extract
  /*# engine.vhdl:361:37 */
  assign n5877 = n5862 ? 1'b1 : n5876;
  /*# engine.vhdl:361:37 */
  assign n5878 = n4379[7]; // extract
  /*# engine.vhdl:361:37 */
  assign n5879 = n5863 ? 1'b1 : n5878;
  /*# engine.vhdl:361:37 */
  assign n5880 = {n5879, n5877, n5875, n5873, n5871, n5869, n5867, n5865};
  /*# engine.vhdl:459:37 */
  assign n5881 = n4824[2]; // extract
  /*# engine.vhdl:459:37 */
  assign n5882 = ~n5881;
  /*# engine.vhdl:459:37 */
  assign n5883 = n4824[1]; // extract
  /*# engine.vhdl:459:37 */
  assign n5884 = ~n5883;
  /*# engine.vhdl:459:37 */
  assign n5885 = n5882 & n5884;
  /*# engine.vhdl:459:37 */
  assign n5886 = n5882 & n5883;
  /*# engine.vhdl:459:37 */
  assign n5887 = n5881 & n5884;
  /*# engine.vhdl:459:37 */
  assign n5888 = n5881 & n5883;
  /*# engine.vhdl:459:37 */
  assign n5889 = n4824[0]; // extract
  /*# engine.vhdl:459:37 */
  assign n5890 = ~n5889;
  /*# engine.vhdl:459:37 */
  assign n5891 = n5885 & n5890;
  /*# engine.vhdl:459:37 */
  assign n5892 = n5885 & n5889;
  /*# engine.vhdl:459:37 */
  assign n5893 = n5886 & n5890;
  /*# engine.vhdl:459:37 */
  assign n5894 = n5886 & n5889;
  /*# engine.vhdl:459:37 */
  assign n5895 = n5887 & n5890;
  /*# engine.vhdl:459:37 */
  assign n5896 = n5887 & n5889;
  /*# engine.vhdl:459:37 */
  assign n5897 = n5888 & n5890;
  /*# engine.vhdl:459:37 */
  assign n5898 = n5888 & n5889;
  /*# engine.vhdl:459:37 */
  assign n5899 = n4828[0]; // extract
  /*# engine.vhdl:459:37 */
  assign n5900 = n5891 ? 1'b1 : n5899;
  /*# engine.vhdl:459:37 */
  assign n5901 = n4828[1]; // extract
  /*# engine.vhdl:459:37 */
  assign n5902 = n5892 ? 1'b1 : n5901;
  /*# engine.vhdl:459:37 */
  assign n5903 = n4828[2]; // extract
  /*# engine.vhdl:459:37 */
  assign n5904 = n5893 ? 1'b1 : n5903;
  /*# engine.vhdl:459:37 */
  assign n5905 = n4828[3]; // extract
  /*# engine.vhdl:459:37 */
  assign n5906 = n5894 ? 1'b1 : n5905;
  /*# engine.vhdl:459:37 */
  assign n5907 = n4828[4]; // extract
  /*# engine.vhdl:459:37 */
  assign n5908 = n5895 ? 1'b1 : n5907;
  /*# engine.vhdl:459:37 */
  assign n5909 = n4828[5]; // extract
  /*# engine.vhdl:459:37 */
  assign n5910 = n5896 ? 1'b1 : n5909;
  /*# engine.vhdl:459:37 */
  assign n5911 = n4828[6]; // extract
  /*# engine.vhdl:459:37 */
  assign n5912 = n5897 ? 1'b1 : n5911;
  /*# engine.vhdl:459:37 */
  assign n5913 = n4828[7]; // extract
  /*# engine.vhdl:459:37 */
  assign n5914 = n5898 ? 1'b1 : n5913;
  /*# engine.vhdl:459:37 */
  assign n5915 = {n5914, n5912, n5910, n5908, n5906, n5904, n5902, n5900};
  /*# engine.vhdl:461:37 */
  assign n5916 = n4824[2]; // extract
  /*# engine.vhdl:461:37 */
  assign n5917 = ~n5916;
  /*# engine.vhdl:461:37 */
  assign n5918 = n4824[1]; // extract
  /*# engine.vhdl:461:37 */
  assign n5919 = ~n5918;
  /*# engine.vhdl:461:37 */
  assign n5920 = n5917 & n5919;
  /*# engine.vhdl:461:37 */
  assign n5921 = n5917 & n5918;
  /*# engine.vhdl:461:37 */
  assign n5922 = n5916 & n5919;
  /*# engine.vhdl:461:37 */
  assign n5923 = n5916 & n5918;
  /*# engine.vhdl:461:37 */
  assign n5924 = n4824[0]; // extract
  /*# engine.vhdl:461:37 */
  assign n5925 = ~n5924;
  /*# engine.vhdl:461:37 */
  assign n5926 = n5920 & n5925;
  /*# engine.vhdl:461:37 */
  assign n5927 = n5920 & n5924;
  /*# engine.vhdl:461:37 */
  assign n5928 = n5921 & n5925;
  /*# engine.vhdl:461:37 */
  assign n5929 = n5921 & n5924;
  /*# engine.vhdl:461:37 */
  assign n5930 = n5922 & n5925;
  /*# engine.vhdl:461:37 */
  assign n5931 = n5922 & n5924;
  /*# engine.vhdl:461:37 */
  assign n5932 = n5923 & n5925;
  /*# engine.vhdl:461:37 */
  assign n5933 = n5923 & n5924;
  /*# engine.vhdl:461:37 */
  assign n5934 = n4834[0]; // extract
  /*# engine.vhdl:461:37 */
  assign n5935 = n5926 ? 1'b1 : n5934;
  /*# engine.vhdl:461:37 */
  assign n5936 = n4834[1]; // extract
  /*# engine.vhdl:461:37 */
  assign n5937 = n5927 ? 1'b1 : n5936;
  /*# engine.vhdl:461:37 */
  assign n5938 = n4834[2]; // extract
  /*# engine.vhdl:461:37 */
  assign n5939 = n5928 ? 1'b1 : n5938;
  /*# engine.vhdl:461:37 */
  assign n5940 = n4834[3]; // extract
  /*# engine.vhdl:461:37 */
  assign n5941 = n5929 ? 1'b1 : n5940;
  /*# engine.vhdl:461:37 */
  assign n5942 = n4834[4]; // extract
  /*# engine.vhdl:461:37 */
  assign n5943 = n5930 ? 1'b1 : n5942;
  /*# engine.vhdl:461:37 */
  assign n5944 = n4834[5]; // extract
  /*# engine.vhdl:461:37 */
  assign n5945 = n5931 ? 1'b1 : n5944;
  /*# engine.vhdl:461:37 */
  assign n5946 = n4834[6]; // extract
  /*# engine.vhdl:461:37 */
  assign n5947 = n5932 ? 1'b1 : n5946;
  /*# engine.vhdl:461:37 */
  assign n5948 = n4834[7]; // extract
  /*# engine.vhdl:461:37 */
  assign n5949 = n5933 ? 1'b1 : n5948;
  /*# engine.vhdl:461:37 */
  assign n5950 = {n5949, n5947, n5945, n5943, n5941, n5939, n5937, n5935};
  /*# engine.vhdl:467:53 */
  assign n5951 = irq_in[n4824 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:101:20 */
  assign n5952 = n5397 << n5399;
  /*# engine.vhdl:101:20 */
  assign n5954 = 5'b00000 - n5371;
  /*# engine.vhdl:101:20 */
  assign n5955 = n5397 >> n5954;
  /*# engine.vhdl:101:20 */
  assign n5956 = n5952 | n5955;
  /*# engine.vhdl:103:16 */
  assign n5957 = n5423 << n5424;
  /*# engine.vhdl:103:16 */
  assign n5959 = 5'b00000 - n5371;
  /*# engine.vhdl:103:16 */
  assign n5960 = n5423 >> n5959;
  /*# engine.vhdl:103:16 */
  assign n5961 = n5957 | n5960;
  /*# engine.vhdl:101:20 */
  assign n5962 = n5446 << n5448;
  /*# engine.vhdl:101:20 */
  assign n5964 = 5'b00000 - n5371;
  /*# engine.vhdl:101:20 */
  assign n5965 = n5446 >> n5964;
  /*# engine.vhdl:101:20 */
  assign n5966 = n5962 | n5965;
  /*# engine.vhdl:103:16 */
  assign n5967 = n5474 << n5475;
  /*# engine.vhdl:103:16 */
  assign n5969 = 5'b00000 - n5371;
  /*# engine.vhdl:103:16 */
  assign n5970 = n5474 >> n5969;
  /*# engine.vhdl:103:16 */
  assign n5971 = n5967 | n5970;
  /*# engine.vhdl:101:20 */
  assign n5972 = n5498 << n5500;
  /*# engine.vhdl:101:20 */
  assign n5974 = 5'b00000 - n5371;
  /*# engine.vhdl:101:20 */
  assign n5975 = n5498 >> n5974;
  /*# engine.vhdl:101:20 */
  assign n5976 = n5972 | n5975;
  /*# engine.vhdl:603:13 */
  assign n5977 = n5736; // extract
  /*# engine.vhdl:603:13 */
  assign n5978 = ~n5977;
  /*# engine.vhdl:603:13 */
  assign n5979 = n5738[31:0]; // extract
  /*# engine.vhdl:603:13 */
  assign n5980 = n5978 ? tx_data : n5979;
  /*# engine.vhdl:603:13 */
  assign n5981 = n5738[63:32]; // extract
  /*# engine.vhdl:603:13 */
  assign n5982 = n5977 ? tx_data : n5981;
  /*# engine.vhdl:603:13 */
  assign n5983 = {n5982, n5980};
  /*# engine.vhdl:613:13 */
  assign n5984 = n5765; // extract
  /*# engine.vhdl:613:13 */
  assign n5985 = ~n5984;
  /*# engine.vhdl:613:13 */
  assign n5986 = n5767[31:0]; // extract
  /*# engine.vhdl:613:13 */
  assign n5987 = n5985 ? n5683 : n5986;
  /*# engine.vhdl:613:13 */
  assign n5988 = n5767[63:32]; // extract
  /*# engine.vhdl:613:13 */
  assign n5989 = n5984 ? n5683 : n5988;
  /*# engine.vhdl:613:13 */
  assign n5990 = {n5989, n5987};
endmodule

module prog_mem_Brtl
  (input  clk,
   input  rst_n,
   input  we,
   input  [7:0] waddr,
   input  [15:0] wdata,
   input  [3:0] pair,
   input  [23:0] raddr,
   output [63:0] rdata);
  wire [2047:0] mem;
  wire [63:0] bank_q;
  wire n2992;
  wire [1:0] n2994;
  wire [1:0] n2997;
  wire [4:0] n2999;
  wire [4:0] n3002;
  wire [4:0] \rd[0]_a ;
  wire [15:0] \rd[0]_q ;
  wire [4:0] n3011;
  wire n3012;
  wire n3013;
  wire n3014;
  wire [4:0] n3015;
  wire [4:0] n3016;
  wire [4:0] n3019;
  wire [4:0] \rd[1]_a ;
  wire [15:0] \rd[1]_q ;
  wire [4:0] n3022;
  wire n3023;
  wire n3024;
  wire n3025;
  wire [4:0] n3026;
  wire [4:0] n3027;
  wire [4:0] n3030;
  wire [4:0] \rd[2]_a ;
  wire [15:0] \rd[2]_q ;
  wire [4:0] n3033;
  wire n3034;
  wire n3035;
  wire n3036;
  wire [4:0] n3037;
  wire [4:0] n3038;
  wire [4:0] n3041;
  wire [4:0] \rd[3]_a ;
  wire [15:0] \rd[3]_q ;
  wire [4:0] n3044;
  wire n3045;
  wire n3046;
  wire n3047;
  wire [4:0] n3048;
  wire [4:0] n3049;
  wire [4:0] n3052;
  wire [15:0] n3055;
  wire n3056;
  wire n3057;
  wire n3058;
  wire [15:0] n3059;
  wire [15:0] n3060;
  wire [15:0] n3061;
  wire n3062;
  wire n3063;
  wire n3064;
  wire [15:0] n3065;
  wire [15:0] n3066;
  wire [15:0] n3067;
  wire n3068;
  wire n3069;
  wire n3070;
  wire [15:0] n3071;
  wire [15:0] n3072;
  wire [15:0] n3073;
  wire n3074;
  wire n3075;
  wire n3076;
  wire [15:0] n3077;
  wire [15:0] n3078;
  wire [63:0] n3079;
  wire [63:0] n3080;
  wire [2047:0] n3081;
  reg [2047:0] n3082;
  wire [6:0] n3083;
  wire n3084;
  wire n3085;
  wire n3086;
  wire n3087;
  wire n3088;
  wire n3089;
  wire n3090;
  wire n3091;
  wire n3092;
  wire n3093;
  wire n3094;
  wire n3095;
  wire n3096;
  wire n3097;
  wire n3098;
  wire n3099;
  wire n3100;
  wire n3101;
  wire n3102;
  wire n3103;
  wire n3104;
  wire n3105;
  wire n3106;
  wire n3107;
  wire n3108;
  wire n3109;
  wire n3110;
  wire n3111;
  wire n3112;
  wire n3113;
  wire n3114;
  wire n3115;
  wire n3116;
  wire n3117;
  wire n3118;
  wire n3119;
  wire n3120;
  wire n3121;
  wire n3122;
  wire n3123;
  wire n3124;
  wire n3125;
  wire n3126;
  wire n3127;
  wire n3128;
  wire n3129;
  wire n3130;
  wire n3131;
  wire n3132;
  wire n3133;
  wire n3134;
  wire n3135;
  wire n3136;
  wire n3137;
  wire n3138;
  wire n3139;
  wire n3140;
  wire n3141;
  wire n3142;
  wire n3143;
  wire n3144;
  wire n3145;
  wire n3146;
  wire n3147;
  wire n3148;
  wire n3149;
  wire n3150;
  wire n3151;
  wire n3152;
  wire n3153;
  wire n3154;
  wire n3155;
  wire n3156;
  wire n3157;
  wire n3158;
  wire n3159;
  wire n3160;
  wire n3161;
  wire n3162;
  wire n3163;
  wire n3164;
  wire n3165;
  wire n3166;
  wire n3167;
  wire n3168;
  wire n3169;
  wire n3170;
  wire n3171;
  wire n3172;
  wire n3173;
  wire n3174;
  wire n3175;
  wire n3176;
  wire n3177;
  wire n3178;
  wire n3179;
  wire n3180;
  wire n3181;
  wire n3182;
  wire n3183;
  wire n3184;
  wire n3185;
  wire n3186;
  wire n3187;
  wire n3188;
  wire n3189;
  wire n3190;
  wire n3191;
  wire n3192;
  wire n3193;
  wire n3194;
  wire n3195;
  wire n3196;
  wire n3197;
  wire n3198;
  wire n3199;
  wire n3200;
  wire n3201;
  wire n3202;
  wire n3203;
  wire n3204;
  wire n3205;
  wire n3206;
  wire n3207;
  wire n3208;
  wire n3209;
  wire n3210;
  wire n3211;
  wire n3212;
  wire n3213;
  wire n3214;
  wire n3215;
  wire n3216;
  wire n3217;
  wire n3218;
  wire n3219;
  wire n3220;
  wire n3221;
  wire n3222;
  wire n3223;
  wire n3224;
  wire n3225;
  wire n3226;
  wire n3227;
  wire n3228;
  wire n3229;
  wire n3230;
  wire n3231;
  wire n3232;
  wire n3233;
  wire n3234;
  wire n3235;
  wire n3236;
  wire n3237;
  wire n3238;
  wire n3239;
  wire n3240;
  wire n3241;
  wire n3242;
  wire n3243;
  wire n3244;
  wire n3245;
  wire n3246;
  wire n3247;
  wire n3248;
  wire n3249;
  wire n3250;
  wire n3251;
  wire n3252;
  wire n3253;
  wire n3254;
  wire n3255;
  wire n3256;
  wire n3257;
  wire n3258;
  wire n3259;
  wire n3260;
  wire n3261;
  wire n3262;
  wire n3263;
  wire n3264;
  wire n3265;
  wire n3266;
  wire n3267;
  wire n3268;
  wire n3269;
  wire n3270;
  wire n3271;
  wire n3272;
  wire n3273;
  wire n3274;
  wire n3275;
  wire n3276;
  wire n3277;
  wire n3278;
  wire n3279;
  wire n3280;
  wire n3281;
  wire n3282;
  wire n3283;
  wire n3284;
  wire n3285;
  wire n3286;
  wire n3287;
  wire n3288;
  wire n3289;
  wire n3290;
  wire n3291;
  wire n3292;
  wire n3293;
  wire n3294;
  wire n3295;
  wire n3296;
  wire n3297;
  wire n3298;
  wire n3299;
  wire n3300;
  wire n3301;
  wire n3302;
  wire n3303;
  wire n3304;
  wire n3305;
  wire n3306;
  wire n3307;
  wire n3308;
  wire n3309;
  wire n3310;
  wire n3311;
  wire n3312;
  wire n3313;
  wire n3314;
  wire n3315;
  wire n3316;
  wire n3317;
  wire n3318;
  wire n3319;
  wire n3320;
  wire n3321;
  wire n3322;
  wire n3323;
  wire n3324;
  wire n3325;
  wire n3326;
  wire n3327;
  wire n3328;
  wire n3329;
  wire n3330;
  wire n3331;
  wire n3332;
  wire n3333;
  wire n3334;
  wire n3335;
  wire n3336;
  wire n3337;
  wire n3338;
  wire n3339;
  wire n3340;
  wire n3341;
  wire n3342;
  wire n3343;
  wire n3344;
  wire n3345;
  wire n3346;
  wire n3347;
  wire n3348;
  wire n3349;
  wire [15:0] n3350;
  wire [15:0] n3351;
  wire [15:0] n3352;
  wire [15:0] n3353;
  wire [15:0] n3354;
  wire [15:0] n3355;
  wire [15:0] n3356;
  wire [15:0] n3357;
  wire [15:0] n3358;
  wire [15:0] n3359;
  wire [15:0] n3360;
  wire [15:0] n3361;
  wire [15:0] n3362;
  wire [15:0] n3363;
  wire [15:0] n3364;
  wire [15:0] n3365;
  wire [15:0] n3366;
  wire [15:0] n3367;
  wire [15:0] n3368;
  wire [15:0] n3369;
  wire [15:0] n3370;
  wire [15:0] n3371;
  wire [15:0] n3372;
  wire [15:0] n3373;
  wire [15:0] n3374;
  wire [15:0] n3375;
  wire [15:0] n3376;
  wire [15:0] n3377;
  wire [15:0] n3378;
  wire [15:0] n3379;
  wire [15:0] n3380;
  wire [15:0] n3381;
  wire [15:0] n3382;
  wire [15:0] n3383;
  wire [15:0] n3384;
  wire [15:0] n3385;
  wire [15:0] n3386;
  wire [15:0] n3387;
  wire [15:0] n3388;
  wire [15:0] n3389;
  wire [15:0] n3390;
  wire [15:0] n3391;
  wire [15:0] n3392;
  wire [15:0] n3393;
  wire [15:0] n3394;
  wire [15:0] n3395;
  wire [15:0] n3396;
  wire [15:0] n3397;
  wire [15:0] n3398;
  wire [15:0] n3399;
  wire [15:0] n3400;
  wire [15:0] n3401;
  wire [15:0] n3402;
  wire [15:0] n3403;
  wire [15:0] n3404;
  wire [15:0] n3405;
  wire [15:0] n3406;
  wire [15:0] n3407;
  wire [15:0] n3408;
  wire [15:0] n3409;
  wire [15:0] n3410;
  wire [15:0] n3411;
  wire [15:0] n3412;
  wire [15:0] n3413;
  wire [15:0] n3414;
  wire [15:0] n3415;
  wire [15:0] n3416;
  wire [15:0] n3417;
  wire [15:0] n3418;
  wire [15:0] n3419;
  wire [15:0] n3420;
  wire [15:0] n3421;
  wire [15:0] n3422;
  wire [15:0] n3423;
  wire [15:0] n3424;
  wire [15:0] n3425;
  wire [15:0] n3426;
  wire [15:0] n3427;
  wire [15:0] n3428;
  wire [15:0] n3429;
  wire [15:0] n3430;
  wire [15:0] n3431;
  wire [15:0] n3432;
  wire [15:0] n3433;
  wire [15:0] n3434;
  wire [15:0] n3435;
  wire [15:0] n3436;
  wire [15:0] n3437;
  wire [15:0] n3438;
  wire [15:0] n3439;
  wire [15:0] n3440;
  wire [15:0] n3441;
  wire [15:0] n3442;
  wire [15:0] n3443;
  wire [15:0] n3444;
  wire [15:0] n3445;
  wire [15:0] n3446;
  wire [15:0] n3447;
  wire [15:0] n3448;
  wire [15:0] n3449;
  wire [15:0] n3450;
  wire [15:0] n3451;
  wire [15:0] n3452;
  wire [15:0] n3453;
  wire [15:0] n3454;
  wire [15:0] n3455;
  wire [15:0] n3456;
  wire [15:0] n3457;
  wire [15:0] n3458;
  wire [15:0] n3459;
  wire [15:0] n3460;
  wire [15:0] n3461;
  wire [15:0] n3462;
  wire [15:0] n3463;
  wire [15:0] n3464;
  wire [15:0] n3465;
  wire [15:0] n3466;
  wire [15:0] n3467;
  wire [15:0] n3468;
  wire [15:0] n3469;
  wire [15:0] n3470;
  wire [15:0] n3471;
  wire [15:0] n3472;
  wire [15:0] n3473;
  wire [15:0] n3474;
  wire [15:0] n3475;
  wire [15:0] n3476;
  wire [15:0] n3477;
  wire [15:0] n3478;
  wire [15:0] n3479;
  wire [15:0] n3480;
  wire [15:0] n3481;
  wire [15:0] n3482;
  wire [15:0] n3483;
  wire [15:0] n3484;
  wire [15:0] n3485;
  wire [15:0] n3486;
  wire [15:0] n3487;
  wire [15:0] n3488;
  wire [15:0] n3489;
  wire [15:0] n3490;
  wire [15:0] n3491;
  wire [15:0] n3492;
  wire [15:0] n3493;
  wire [15:0] n3494;
  wire [15:0] n3495;
  wire [15:0] n3496;
  wire [15:0] n3497;
  wire [15:0] n3498;
  wire [15:0] n3499;
  wire [15:0] n3500;
  wire [15:0] n3501;
  wire [15:0] n3502;
  wire [15:0] n3503;
  wire [15:0] n3504;
  wire [15:0] n3505;
  wire [15:0] n3506;
  wire [15:0] n3507;
  wire [15:0] n3508;
  wire [15:0] n3509;
  wire [15:0] n3510;
  wire [15:0] n3511;
  wire [15:0] n3512;
  wire [15:0] n3513;
  wire [15:0] n3514;
  wire [15:0] n3515;
  wire [15:0] n3516;
  wire [15:0] n3517;
  wire [15:0] n3518;
  wire [15:0] n3519;
  wire [15:0] n3520;
  wire [15:0] n3521;
  wire [15:0] n3522;
  wire [15:0] n3523;
  wire [15:0] n3524;
  wire [15:0] n3525;
  wire [15:0] n3526;
  wire [15:0] n3527;
  wire [15:0] n3528;
  wire [15:0] n3529;
  wire [15:0] n3530;
  wire [15:0] n3531;
  wire [15:0] n3532;
  wire [15:0] n3533;
  wire [15:0] n3534;
  wire [15:0] n3535;
  wire [15:0] n3536;
  wire [15:0] n3537;
  wire [15:0] n3538;
  wire [15:0] n3539;
  wire [15:0] n3540;
  wire [15:0] n3541;
  wire [15:0] n3542;
  wire [15:0] n3543;
  wire [15:0] n3544;
  wire [15:0] n3545;
  wire [15:0] n3546;
  wire [15:0] n3547;
  wire [15:0] n3548;
  wire [15:0] n3549;
  wire [15:0] n3550;
  wire [15:0] n3551;
  wire [15:0] n3552;
  wire [15:0] n3553;
  wire [15:0] n3554;
  wire [15:0] n3555;
  wire [15:0] n3556;
  wire [15:0] n3557;
  wire [15:0] n3558;
  wire [15:0] n3559;
  wire [15:0] n3560;
  wire [15:0] n3561;
  wire [15:0] n3562;
  wire [15:0] n3563;
  wire [15:0] n3564;
  wire [15:0] n3565;
  wire [15:0] n3566;
  wire [15:0] n3567;
  wire [15:0] n3568;
  wire [15:0] n3569;
  wire [15:0] n3570;
  wire [15:0] n3571;
  wire [15:0] n3572;
  wire [15:0] n3573;
  wire [15:0] n3574;
  wire [15:0] n3575;
  wire [15:0] n3576;
  wire [15:0] n3577;
  wire [15:0] n3578;
  wire [15:0] n3579;
  wire [15:0] n3580;
  wire [15:0] n3581;
  wire [15:0] n3582;
  wire [15:0] n3583;
  wire [15:0] n3584;
  wire [15:0] n3585;
  wire [15:0] n3586;
  wire [15:0] n3587;
  wire [15:0] n3588;
  wire [15:0] n3589;
  wire [15:0] n3590;
  wire [15:0] n3591;
  wire [15:0] n3592;
  wire [15:0] n3593;
  wire [15:0] n3594;
  wire [15:0] n3595;
  wire [15:0] n3596;
  wire [15:0] n3597;
  wire [15:0] n3598;
  wire [15:0] n3599;
  wire [15:0] n3600;
  wire [15:0] n3601;
  wire [15:0] n3602;
  wire [15:0] n3603;
  wire [15:0] n3604;
  wire [15:0] n3605;
  wire [2047:0] n3606;
  wire [511:0] n3607;
  wire [15:0] n3608;
  wire [1023:0] n3609;
  wire [511:0] n3610;
  wire [15:0] n3611;
  wire [1535:0] n3612;
  wire [511:0] n3613;
  wire [15:0] n3614;
  wire [511:0] n3615;
  wire [15:0] n3616;
  assign rdata = n3080; //(module output)
  /*# prog_mem.vhdl:27:12 */
  assign mem = n3082; // (signal)
  /*# prog_mem.vhdl:28:12 */
  assign bank_q = n3079; // (signal)
  /*# prog_mem.vhdl:34:18 */
  assign n2992 = ~rst_n;
  /*# prog_mem.vhdl:38:37 */
  assign n2994 = waddr[7:6]; // extract
  /*# prog_mem.vhdl:38:21 */
  assign n2997 = 2'b11 - n2994;
  /*# prog_mem.vhdl:38:68 */
  assign n2999 = waddr[4:0]; // extract
  /*# prog_mem.vhdl:38:52 */
  assign n3002 = 5'b11111 - n2999;
  /*# prog_mem.vhdl:47:16 */
  assign \rd[0]_a  = n3015; // (signal)
  /*# prog_mem.vhdl:48:16 */
  assign \rd[0]_q  = n3608; // (signal)
  /*# prog_mem.vhdl:50:23 */
  assign n3011 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:50:54 */
  assign n3012 = pair[3]; // extract
  /*# prog_mem.vhdl:50:78 */
  assign n3013 = raddr[5]; // extract
  /*# prog_mem.vhdl:50:65 */
  assign n3014 = n3013 & n3012;
  /*# prog_mem.vhdl:50:45 */
  assign n3015 = n3014 ? n3011 : n3016;
  /*# prog_mem.vhdl:51:27 */
  assign n3016 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3019 = 5'b11111 - \rd[0]_a ;
  /*# prog_mem.vhdl:47:16 */
  assign \rd[1]_a  = n3026; // (signal)
  /*# prog_mem.vhdl:48:16 */
  assign \rd[1]_q  = n3611; // (signal)
  /*# prog_mem.vhdl:50:23 */
  assign n3022 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:50:54 */
  assign n3023 = pair[0]; // extract
  /*# prog_mem.vhdl:50:78 */
  assign n3024 = raddr[23]; // extract
  /*# prog_mem.vhdl:50:65 */
  assign n3025 = n3024 & n3023;
  /*# prog_mem.vhdl:50:45 */
  assign n3026 = n3025 ? n3022 : n3027;
  /*# prog_mem.vhdl:51:27 */
  assign n3027 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3030 = 5'b11111 - \rd[1]_a ;
  /*# prog_mem.vhdl:47:16 */
  assign \rd[2]_a  = n3037; // (signal)
  /*# prog_mem.vhdl:48:16 */
  assign \rd[2]_q  = n3614; // (signal)
  /*# prog_mem.vhdl:50:23 */
  assign n3033 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:50:54 */
  assign n3034 = pair[1]; // extract
  /*# prog_mem.vhdl:50:78 */
  assign n3035 = raddr[17]; // extract
  /*# prog_mem.vhdl:50:65 */
  assign n3036 = n3035 & n3034;
  /*# prog_mem.vhdl:50:45 */
  assign n3037 = n3036 ? n3033 : n3038;
  /*# prog_mem.vhdl:51:27 */
  assign n3038 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3041 = 5'b11111 - \rd[2]_a ;
  /*# prog_mem.vhdl:47:16 */
  assign \rd[3]_a  = n3048; // (signal)
  /*# prog_mem.vhdl:48:16 */
  assign \rd[3]_q  = n3616; // (signal)
  /*# prog_mem.vhdl:50:23 */
  assign n3044 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:50:54 */
  assign n3045 = pair[2]; // extract
  /*# prog_mem.vhdl:50:78 */
  assign n3046 = raddr[11]; // extract
  /*# prog_mem.vhdl:50:65 */
  assign n3047 = n3046 & n3045;
  /*# prog_mem.vhdl:50:45 */
  assign n3048 = n3047 ? n3044 : n3049;
  /*# prog_mem.vhdl:51:27 */
  assign n3049 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3052 = 5'b11111 - \rd[3]_a ;
  /*# prog_mem.vhdl:57:27 */
  assign n3055 = bank_q[47:32]; // extract
  /*# prog_mem.vhdl:57:58 */
  assign n3056 = pair[0]; // extract
  /*# prog_mem.vhdl:57:80 */
  assign n3057 = raddr[23]; // extract
  /*# prog_mem.vhdl:57:68 */
  assign n3058 = n3057 & n3056;
  /*# prog_mem.vhdl:57:49 */
  assign n3059 = n3058 ? n3055 : n3060;
  /*# prog_mem.vhdl:58:32 */
  assign n3060 = bank_q[63:48]; // extract
  /*# prog_mem.vhdl:57:27 */
  assign n3061 = bank_q[31:16]; // extract
  /*# prog_mem.vhdl:57:58 */
  assign n3062 = pair[1]; // extract
  /*# prog_mem.vhdl:57:80 */
  assign n3063 = raddr[17]; // extract
  /*# prog_mem.vhdl:57:68 */
  assign n3064 = n3063 & n3062;
  /*# prog_mem.vhdl:57:49 */
  assign n3065 = n3064 ? n3061 : n3066;
  /*# prog_mem.vhdl:58:32 */
  assign n3066 = bank_q[47:32]; // extract
  /*# prog_mem.vhdl:57:27 */
  assign n3067 = bank_q[15:0]; // extract
  /*# prog_mem.vhdl:57:58 */
  assign n3068 = pair[2]; // extract
  /*# prog_mem.vhdl:57:80 */
  assign n3069 = raddr[11]; // extract
  /*# prog_mem.vhdl:57:68 */
  assign n3070 = n3069 & n3068;
  /*# prog_mem.vhdl:57:49 */
  assign n3071 = n3070 ? n3067 : n3072;
  /*# prog_mem.vhdl:58:32 */
  assign n3072 = bank_q[31:16]; // extract
  /*# prog_mem.vhdl:57:27 */
  assign n3073 = bank_q[63:48]; // extract
  /*# prog_mem.vhdl:57:58 */
  assign n3074 = pair[3]; // extract
  /*# prog_mem.vhdl:57:80 */
  assign n3075 = raddr[5]; // extract
  /*# prog_mem.vhdl:57:68 */
  assign n3076 = n3075 & n3074;
  /*# prog_mem.vhdl:57:49 */
  assign n3077 = n3076 ? n3073 : n3078;
  /*# prog_mem.vhdl:58:32 */
  assign n3078 = bank_q[15:0]; // extract
  /*# prog_mem.vhdl:28:12 */
  assign n3079 = {\rd[0]_q , \rd[1]_q , \rd[2]_q , \rd[3]_q };
  /*# prog_mem.vhdl:20:9 */
  assign n3080 = {n3059, n3065, n3071, n3077};
  /*# prog_mem.vhdl:36:9 */
  assign n3081 = we ? n3606 : mem;
  /*# prog_mem.vhdl:36:9 */
  always @(posedge clk or posedge n2992)
    if (n2992)
      n3082 <= 2048'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    else
      n3082 <= n3081;
  /*# prog_mem.vhdl:38:21 */
  assign n3083 = {n2997, n3002};
  /*# prog_mem.vhdl:38:17 */
  assign n3084 = n3083[6]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3085 = ~n3084;
  /*# prog_mem.vhdl:38:17 */
  assign n3086 = n3083[5]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3087 = ~n3086;
  /*# prog_mem.vhdl:38:17 */
  assign n3088 = n3085 & n3087;
  /*# prog_mem.vhdl:38:17 */
  assign n3089 = n3085 & n3086;
  /*# prog_mem.vhdl:38:17 */
  assign n3090 = n3084 & n3087;
  /*# prog_mem.vhdl:38:17 */
  assign n3091 = n3084 & n3086;
  /*# prog_mem.vhdl:38:17 */
  assign n3092 = n3083[4]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3093 = ~n3092;
  /*# prog_mem.vhdl:38:17 */
  assign n3094 = n3088 & n3093;
  /*# prog_mem.vhdl:38:17 */
  assign n3095 = n3088 & n3092;
  /*# prog_mem.vhdl:38:17 */
  assign n3096 = n3089 & n3093;
  /*# prog_mem.vhdl:38:17 */
  assign n3097 = n3089 & n3092;
  /*# prog_mem.vhdl:38:17 */
  assign n3098 = n3090 & n3093;
  /*# prog_mem.vhdl:38:17 */
  assign n3099 = n3090 & n3092;
  /*# prog_mem.vhdl:38:17 */
  assign n3100 = n3091 & n3093;
  /*# prog_mem.vhdl:38:17 */
  assign n3101 = n3091 & n3092;
  /*# prog_mem.vhdl:38:17 */
  assign n3102 = n3083[3]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3103 = ~n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3104 = n3094 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3105 = n3094 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3106 = n3095 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3107 = n3095 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3108 = n3096 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3109 = n3096 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3110 = n3097 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3111 = n3097 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3112 = n3098 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3113 = n3098 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3114 = n3099 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3115 = n3099 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3116 = n3100 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3117 = n3100 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3118 = n3101 & n3103;
  /*# prog_mem.vhdl:38:17 */
  assign n3119 = n3101 & n3102;
  /*# prog_mem.vhdl:38:17 */
  assign n3120 = n3083[2]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3121 = ~n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3122 = n3104 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3123 = n3104 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3124 = n3105 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3125 = n3105 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3126 = n3106 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3127 = n3106 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3128 = n3107 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3129 = n3107 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3130 = n3108 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3131 = n3108 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3132 = n3109 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3133 = n3109 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3134 = n3110 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3135 = n3110 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3136 = n3111 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3137 = n3111 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3138 = n3112 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3139 = n3112 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3140 = n3113 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3141 = n3113 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3142 = n3114 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3143 = n3114 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3144 = n3115 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3145 = n3115 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3146 = n3116 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3147 = n3116 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3148 = n3117 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3149 = n3117 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3150 = n3118 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3151 = n3118 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3152 = n3119 & n3121;
  /*# prog_mem.vhdl:38:17 */
  assign n3153 = n3119 & n3120;
  /*# prog_mem.vhdl:38:17 */
  assign n3154 = n3083[1]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3155 = ~n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3156 = n3122 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3157 = n3122 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3158 = n3123 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3159 = n3123 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3160 = n3124 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3161 = n3124 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3162 = n3125 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3163 = n3125 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3164 = n3126 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3165 = n3126 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3166 = n3127 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3167 = n3127 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3168 = n3128 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3169 = n3128 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3170 = n3129 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3171 = n3129 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3172 = n3130 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3173 = n3130 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3174 = n3131 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3175 = n3131 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3176 = n3132 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3177 = n3132 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3178 = n3133 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3179 = n3133 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3180 = n3134 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3181 = n3134 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3182 = n3135 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3183 = n3135 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3184 = n3136 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3185 = n3136 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3186 = n3137 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3187 = n3137 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3188 = n3138 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3189 = n3138 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3190 = n3139 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3191 = n3139 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3192 = n3140 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3193 = n3140 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3194 = n3141 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3195 = n3141 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3196 = n3142 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3197 = n3142 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3198 = n3143 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3199 = n3143 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3200 = n3144 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3201 = n3144 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3202 = n3145 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3203 = n3145 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3204 = n3146 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3205 = n3146 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3206 = n3147 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3207 = n3147 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3208 = n3148 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3209 = n3148 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3210 = n3149 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3211 = n3149 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3212 = n3150 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3213 = n3150 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3214 = n3151 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3215 = n3151 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3216 = n3152 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3217 = n3152 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3218 = n3153 & n3155;
  /*# prog_mem.vhdl:38:17 */
  assign n3219 = n3153 & n3154;
  /*# prog_mem.vhdl:38:17 */
  assign n3220 = n3083[0]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3221 = ~n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3222 = n3156 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3223 = n3156 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3224 = n3157 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3225 = n3157 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3226 = n3158 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3227 = n3158 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3228 = n3159 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3229 = n3159 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3230 = n3160 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3231 = n3160 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3232 = n3161 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3233 = n3161 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3234 = n3162 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3235 = n3162 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3236 = n3163 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3237 = n3163 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3238 = n3164 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3239 = n3164 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3240 = n3165 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3241 = n3165 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3242 = n3166 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3243 = n3166 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3244 = n3167 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3245 = n3167 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3246 = n3168 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3247 = n3168 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3248 = n3169 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3249 = n3169 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3250 = n3170 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3251 = n3170 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3252 = n3171 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3253 = n3171 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3254 = n3172 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3255 = n3172 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3256 = n3173 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3257 = n3173 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3258 = n3174 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3259 = n3174 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3260 = n3175 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3261 = n3175 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3262 = n3176 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3263 = n3176 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3264 = n3177 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3265 = n3177 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3266 = n3178 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3267 = n3178 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3268 = n3179 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3269 = n3179 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3270 = n3180 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3271 = n3180 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3272 = n3181 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3273 = n3181 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3274 = n3182 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3275 = n3182 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3276 = n3183 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3277 = n3183 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3278 = n3184 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3279 = n3184 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3280 = n3185 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3281 = n3185 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3282 = n3186 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3283 = n3186 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3284 = n3187 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3285 = n3187 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3286 = n3188 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3287 = n3188 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3288 = n3189 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3289 = n3189 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3290 = n3190 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3291 = n3190 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3292 = n3191 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3293 = n3191 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3294 = n3192 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3295 = n3192 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3296 = n3193 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3297 = n3193 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3298 = n3194 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3299 = n3194 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3300 = n3195 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3301 = n3195 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3302 = n3196 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3303 = n3196 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3304 = n3197 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3305 = n3197 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3306 = n3198 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3307 = n3198 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3308 = n3199 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3309 = n3199 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3310 = n3200 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3311 = n3200 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3312 = n3201 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3313 = n3201 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3314 = n3202 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3315 = n3202 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3316 = n3203 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3317 = n3203 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3318 = n3204 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3319 = n3204 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3320 = n3205 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3321 = n3205 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3322 = n3206 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3323 = n3206 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3324 = n3207 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3325 = n3207 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3326 = n3208 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3327 = n3208 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3328 = n3209 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3329 = n3209 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3330 = n3210 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3331 = n3210 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3332 = n3211 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3333 = n3211 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3334 = n3212 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3335 = n3212 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3336 = n3213 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3337 = n3213 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3338 = n3214 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3339 = n3214 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3340 = n3215 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3341 = n3215 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3342 = n3216 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3343 = n3216 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3344 = n3217 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3345 = n3217 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3346 = n3218 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3347 = n3218 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3348 = n3219 & n3221;
  /*# prog_mem.vhdl:38:17 */
  assign n3349 = n3219 & n3220;
  /*# prog_mem.vhdl:38:17 */
  assign n3350 = mem[15:0]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3351 = n3222 ? wdata : n3350;
  /*# prog_mem.vhdl:38:17 */
  assign n3352 = mem[31:16]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3353 = n3223 ? wdata : n3352;
  /*# prog_mem.vhdl:38:17 */
  assign n3354 = mem[47:32]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3355 = n3224 ? wdata : n3354;
  /*# prog_mem.vhdl:38:17 */
  assign n3356 = mem[63:48]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3357 = n3225 ? wdata : n3356;
  /*# prog_mem.vhdl:38:17 */
  assign n3358 = mem[79:64]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3359 = n3226 ? wdata : n3358;
  /*# prog_mem.vhdl:38:17 */
  assign n3360 = mem[95:80]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3361 = n3227 ? wdata : n3360;
  /*# prog_mem.vhdl:38:17 */
  assign n3362 = mem[111:96]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3363 = n3228 ? wdata : n3362;
  /*# prog_mem.vhdl:38:17 */
  assign n3364 = mem[127:112]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3365 = n3229 ? wdata : n3364;
  /*# prog_mem.vhdl:38:17 */
  assign n3366 = mem[143:128]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3367 = n3230 ? wdata : n3366;
  /*# prog_mem.vhdl:38:17 */
  assign n3368 = mem[159:144]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3369 = n3231 ? wdata : n3368;
  /*# prog_mem.vhdl:38:17 */
  assign n3370 = mem[175:160]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3371 = n3232 ? wdata : n3370;
  /*# prog_mem.vhdl:38:17 */
  assign n3372 = mem[191:176]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3373 = n3233 ? wdata : n3372;
  /*# prog_mem.vhdl:38:17 */
  assign n3374 = mem[207:192]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3375 = n3234 ? wdata : n3374;
  /*# prog_mem.vhdl:38:17 */
  assign n3376 = mem[223:208]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3377 = n3235 ? wdata : n3376;
  /*# prog_mem.vhdl:38:17 */
  assign n3378 = mem[239:224]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3379 = n3236 ? wdata : n3378;
  /*# prog_mem.vhdl:38:17 */
  assign n3380 = mem[255:240]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3381 = n3237 ? wdata : n3380;
  /*# prog_mem.vhdl:38:17 */
  assign n3382 = mem[271:256]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3383 = n3238 ? wdata : n3382;
  /*# prog_mem.vhdl:38:17 */
  assign n3384 = mem[287:272]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3385 = n3239 ? wdata : n3384;
  /*# prog_mem.vhdl:38:17 */
  assign n3386 = mem[303:288]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3387 = n3240 ? wdata : n3386;
  /*# prog_mem.vhdl:38:17 */
  assign n3388 = mem[319:304]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3389 = n3241 ? wdata : n3388;
  /*# prog_mem.vhdl:38:17 */
  assign n3390 = mem[335:320]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3391 = n3242 ? wdata : n3390;
  /*# prog_mem.vhdl:38:17 */
  assign n3392 = mem[351:336]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3393 = n3243 ? wdata : n3392;
  /*# prog_mem.vhdl:38:17 */
  assign n3394 = mem[367:352]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3395 = n3244 ? wdata : n3394;
  /*# prog_mem.vhdl:38:17 */
  assign n3396 = mem[383:368]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3397 = n3245 ? wdata : n3396;
  /*# prog_mem.vhdl:38:17 */
  assign n3398 = mem[399:384]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3399 = n3246 ? wdata : n3398;
  /*# prog_mem.vhdl:38:17 */
  assign n3400 = mem[415:400]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3401 = n3247 ? wdata : n3400;
  /*# prog_mem.vhdl:38:17 */
  assign n3402 = mem[431:416]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3403 = n3248 ? wdata : n3402;
  /*# prog_mem.vhdl:38:17 */
  assign n3404 = mem[447:432]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3405 = n3249 ? wdata : n3404;
  /*# prog_mem.vhdl:38:17 */
  assign n3406 = mem[463:448]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3407 = n3250 ? wdata : n3406;
  /*# prog_mem.vhdl:38:17 */
  assign n3408 = mem[479:464]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3409 = n3251 ? wdata : n3408;
  /*# prog_mem.vhdl:38:17 */
  assign n3410 = mem[495:480]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3411 = n3252 ? wdata : n3410;
  /*# prog_mem.vhdl:38:17 */
  assign n3412 = mem[511:496]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3413 = n3253 ? wdata : n3412;
  /*# prog_mem.vhdl:38:17 */
  assign n3414 = mem[527:512]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3415 = n3254 ? wdata : n3414;
  /*# prog_mem.vhdl:38:17 */
  assign n3416 = mem[543:528]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3417 = n3255 ? wdata : n3416;
  /*# prog_mem.vhdl:38:17 */
  assign n3418 = mem[559:544]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3419 = n3256 ? wdata : n3418;
  /*# prog_mem.vhdl:38:17 */
  assign n3420 = mem[575:560]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3421 = n3257 ? wdata : n3420;
  /*# prog_mem.vhdl:38:17 */
  assign n3422 = mem[591:576]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3423 = n3258 ? wdata : n3422;
  /*# prog_mem.vhdl:38:17 */
  assign n3424 = mem[607:592]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3425 = n3259 ? wdata : n3424;
  /*# prog_mem.vhdl:38:17 */
  assign n3426 = mem[623:608]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3427 = n3260 ? wdata : n3426;
  /*# prog_mem.vhdl:38:17 */
  assign n3428 = mem[639:624]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3429 = n3261 ? wdata : n3428;
  /*# prog_mem.vhdl:38:17 */
  assign n3430 = mem[655:640]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3431 = n3262 ? wdata : n3430;
  /*# prog_mem.vhdl:38:17 */
  assign n3432 = mem[671:656]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3433 = n3263 ? wdata : n3432;
  /*# prog_mem.vhdl:38:17 */
  assign n3434 = mem[687:672]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3435 = n3264 ? wdata : n3434;
  /*# prog_mem.vhdl:38:17 */
  assign n3436 = mem[703:688]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3437 = n3265 ? wdata : n3436;
  /*# prog_mem.vhdl:38:17 */
  assign n3438 = mem[719:704]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3439 = n3266 ? wdata : n3438;
  /*# prog_mem.vhdl:38:17 */
  assign n3440 = mem[735:720]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3441 = n3267 ? wdata : n3440;
  /*# prog_mem.vhdl:38:17 */
  assign n3442 = mem[751:736]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3443 = n3268 ? wdata : n3442;
  /*# prog_mem.vhdl:38:17 */
  assign n3444 = mem[767:752]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3445 = n3269 ? wdata : n3444;
  /*# prog_mem.vhdl:38:17 */
  assign n3446 = mem[783:768]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3447 = n3270 ? wdata : n3446;
  /*# prog_mem.vhdl:38:17 */
  assign n3448 = mem[799:784]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3449 = n3271 ? wdata : n3448;
  /*# prog_mem.vhdl:38:17 */
  assign n3450 = mem[815:800]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3451 = n3272 ? wdata : n3450;
  /*# prog_mem.vhdl:38:17 */
  assign n3452 = mem[831:816]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3453 = n3273 ? wdata : n3452;
  /*# prog_mem.vhdl:38:17 */
  assign n3454 = mem[847:832]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3455 = n3274 ? wdata : n3454;
  /*# prog_mem.vhdl:38:17 */
  assign n3456 = mem[863:848]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3457 = n3275 ? wdata : n3456;
  /*# prog_mem.vhdl:38:17 */
  assign n3458 = mem[879:864]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3459 = n3276 ? wdata : n3458;
  /*# prog_mem.vhdl:38:17 */
  assign n3460 = mem[895:880]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3461 = n3277 ? wdata : n3460;
  /*# prog_mem.vhdl:38:17 */
  assign n3462 = mem[911:896]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3463 = n3278 ? wdata : n3462;
  /*# prog_mem.vhdl:38:17 */
  assign n3464 = mem[927:912]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3465 = n3279 ? wdata : n3464;
  /*# prog_mem.vhdl:38:17 */
  assign n3466 = mem[943:928]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3467 = n3280 ? wdata : n3466;
  /*# prog_mem.vhdl:38:17 */
  assign n3468 = mem[959:944]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3469 = n3281 ? wdata : n3468;
  /*# prog_mem.vhdl:38:17 */
  assign n3470 = mem[975:960]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3471 = n3282 ? wdata : n3470;
  /*# prog_mem.vhdl:38:17 */
  assign n3472 = mem[991:976]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3473 = n3283 ? wdata : n3472;
  /*# prog_mem.vhdl:38:17 */
  assign n3474 = mem[1007:992]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3475 = n3284 ? wdata : n3474;
  /*# prog_mem.vhdl:38:17 */
  assign n3476 = mem[1023:1008]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3477 = n3285 ? wdata : n3476;
  /*# prog_mem.vhdl:38:17 */
  assign n3478 = mem[1039:1024]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3479 = n3286 ? wdata : n3478;
  /*# prog_mem.vhdl:38:17 */
  assign n3480 = mem[1055:1040]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3481 = n3287 ? wdata : n3480;
  /*# prog_mem.vhdl:38:17 */
  assign n3482 = mem[1071:1056]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3483 = n3288 ? wdata : n3482;
  /*# prog_mem.vhdl:38:17 */
  assign n3484 = mem[1087:1072]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3485 = n3289 ? wdata : n3484;
  /*# prog_mem.vhdl:38:17 */
  assign n3486 = mem[1103:1088]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3487 = n3290 ? wdata : n3486;
  /*# prog_mem.vhdl:38:17 */
  assign n3488 = mem[1119:1104]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3489 = n3291 ? wdata : n3488;
  /*# prog_mem.vhdl:38:17 */
  assign n3490 = mem[1135:1120]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3491 = n3292 ? wdata : n3490;
  /*# prog_mem.vhdl:38:17 */
  assign n3492 = mem[1151:1136]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3493 = n3293 ? wdata : n3492;
  /*# prog_mem.vhdl:38:17 */
  assign n3494 = mem[1167:1152]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3495 = n3294 ? wdata : n3494;
  /*# prog_mem.vhdl:38:17 */
  assign n3496 = mem[1183:1168]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3497 = n3295 ? wdata : n3496;
  /*# prog_mem.vhdl:38:17 */
  assign n3498 = mem[1199:1184]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3499 = n3296 ? wdata : n3498;
  /*# prog_mem.vhdl:38:17 */
  assign n3500 = mem[1215:1200]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3501 = n3297 ? wdata : n3500;
  /*# prog_mem.vhdl:38:17 */
  assign n3502 = mem[1231:1216]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3503 = n3298 ? wdata : n3502;
  /*# prog_mem.vhdl:38:17 */
  assign n3504 = mem[1247:1232]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3505 = n3299 ? wdata : n3504;
  /*# prog_mem.vhdl:38:17 */
  assign n3506 = mem[1263:1248]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3507 = n3300 ? wdata : n3506;
  /*# prog_mem.vhdl:38:17 */
  assign n3508 = mem[1279:1264]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3509 = n3301 ? wdata : n3508;
  /*# prog_mem.vhdl:38:17 */
  assign n3510 = mem[1295:1280]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3511 = n3302 ? wdata : n3510;
  /*# prog_mem.vhdl:38:17 */
  assign n3512 = mem[1311:1296]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3513 = n3303 ? wdata : n3512;
  /*# prog_mem.vhdl:38:17 */
  assign n3514 = mem[1327:1312]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3515 = n3304 ? wdata : n3514;
  /*# prog_mem.vhdl:38:17 */
  assign n3516 = mem[1343:1328]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3517 = n3305 ? wdata : n3516;
  /*# prog_mem.vhdl:38:17 */
  assign n3518 = mem[1359:1344]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3519 = n3306 ? wdata : n3518;
  /*# prog_mem.vhdl:38:17 */
  assign n3520 = mem[1375:1360]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3521 = n3307 ? wdata : n3520;
  /*# prog_mem.vhdl:38:17 */
  assign n3522 = mem[1391:1376]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3523 = n3308 ? wdata : n3522;
  /*# prog_mem.vhdl:38:17 */
  assign n3524 = mem[1407:1392]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3525 = n3309 ? wdata : n3524;
  /*# prog_mem.vhdl:38:17 */
  assign n3526 = mem[1423:1408]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3527 = n3310 ? wdata : n3526;
  /*# prog_mem.vhdl:38:17 */
  assign n3528 = mem[1439:1424]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3529 = n3311 ? wdata : n3528;
  /*# prog_mem.vhdl:38:17 */
  assign n3530 = mem[1455:1440]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3531 = n3312 ? wdata : n3530;
  /*# prog_mem.vhdl:38:17 */
  assign n3532 = mem[1471:1456]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3533 = n3313 ? wdata : n3532;
  /*# prog_mem.vhdl:38:17 */
  assign n3534 = mem[1487:1472]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3535 = n3314 ? wdata : n3534;
  /*# prog_mem.vhdl:38:17 */
  assign n3536 = mem[1503:1488]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3537 = n3315 ? wdata : n3536;
  /*# prog_mem.vhdl:38:17 */
  assign n3538 = mem[1519:1504]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3539 = n3316 ? wdata : n3538;
  /*# prog_mem.vhdl:38:17 */
  assign n3540 = mem[1535:1520]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3541 = n3317 ? wdata : n3540;
  /*# prog_mem.vhdl:38:17 */
  assign n3542 = mem[1551:1536]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3543 = n3318 ? wdata : n3542;
  /*# prog_mem.vhdl:38:17 */
  assign n3544 = mem[1567:1552]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3545 = n3319 ? wdata : n3544;
  /*# prog_mem.vhdl:38:17 */
  assign n3546 = mem[1583:1568]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3547 = n3320 ? wdata : n3546;
  /*# prog_mem.vhdl:38:17 */
  assign n3548 = mem[1599:1584]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3549 = n3321 ? wdata : n3548;
  /*# prog_mem.vhdl:38:17 */
  assign n3550 = mem[1615:1600]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3551 = n3322 ? wdata : n3550;
  /*# prog_mem.vhdl:38:17 */
  assign n3552 = mem[1631:1616]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3553 = n3323 ? wdata : n3552;
  /*# prog_mem.vhdl:38:17 */
  assign n3554 = mem[1647:1632]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3555 = n3324 ? wdata : n3554;
  /*# prog_mem.vhdl:38:17 */
  assign n3556 = mem[1663:1648]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3557 = n3325 ? wdata : n3556;
  /*# prog_mem.vhdl:38:17 */
  assign n3558 = mem[1679:1664]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3559 = n3326 ? wdata : n3558;
  /*# prog_mem.vhdl:38:17 */
  assign n3560 = mem[1695:1680]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3561 = n3327 ? wdata : n3560;
  /*# prog_mem.vhdl:38:17 */
  assign n3562 = mem[1711:1696]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3563 = n3328 ? wdata : n3562;
  /*# prog_mem.vhdl:38:17 */
  assign n3564 = mem[1727:1712]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3565 = n3329 ? wdata : n3564;
  /*# prog_mem.vhdl:38:17 */
  assign n3566 = mem[1743:1728]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3567 = n3330 ? wdata : n3566;
  /*# prog_mem.vhdl:38:17 */
  assign n3568 = mem[1759:1744]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3569 = n3331 ? wdata : n3568;
  /*# prog_mem.vhdl:38:17 */
  assign n3570 = mem[1775:1760]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3571 = n3332 ? wdata : n3570;
  /*# prog_mem.vhdl:38:17 */
  assign n3572 = mem[1791:1776]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3573 = n3333 ? wdata : n3572;
  /*# prog_mem.vhdl:38:17 */
  assign n3574 = mem[1807:1792]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3575 = n3334 ? wdata : n3574;
  /*# prog_mem.vhdl:38:17 */
  assign n3576 = mem[1823:1808]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3577 = n3335 ? wdata : n3576;
  /*# prog_mem.vhdl:38:17 */
  assign n3578 = mem[1839:1824]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3579 = n3336 ? wdata : n3578;
  /*# prog_mem.vhdl:38:17 */
  assign n3580 = mem[1855:1840]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3581 = n3337 ? wdata : n3580;
  /*# prog_mem.vhdl:38:17 */
  assign n3582 = mem[1871:1856]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3583 = n3338 ? wdata : n3582;
  /*# prog_mem.vhdl:38:17 */
  assign n3584 = mem[1887:1872]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3585 = n3339 ? wdata : n3584;
  /*# prog_mem.vhdl:38:17 */
  assign n3586 = mem[1903:1888]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3587 = n3340 ? wdata : n3586;
  /*# prog_mem.vhdl:38:17 */
  assign n3588 = mem[1919:1904]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3589 = n3341 ? wdata : n3588;
  /*# prog_mem.vhdl:38:17 */
  assign n3590 = mem[1935:1920]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3591 = n3342 ? wdata : n3590;
  /*# prog_mem.vhdl:38:17 */
  assign n3592 = mem[1951:1936]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3593 = n3343 ? wdata : n3592;
  /*# prog_mem.vhdl:38:17 */
  assign n3594 = mem[1967:1952]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3595 = n3344 ? wdata : n3594;
  /*# prog_mem.vhdl:38:17 */
  assign n3596 = mem[1983:1968]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3597 = n3345 ? wdata : n3596;
  /*# prog_mem.vhdl:38:17 */
  assign n3598 = mem[1999:1984]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3599 = n3346 ? wdata : n3598;
  /*# prog_mem.vhdl:38:17 */
  assign n3600 = mem[2015:2000]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3601 = n3347 ? wdata : n3600;
  /*# prog_mem.vhdl:38:17 */
  assign n3602 = mem[2031:2016]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3603 = n3348 ? wdata : n3602;
  /*# prog_mem.vhdl:38:17 */
  assign n3604 = mem[2047:2032]; // extract
  /*# prog_mem.vhdl:38:17 */
  assign n3605 = n3349 ? wdata : n3604;
  /*# prog_mem.vhdl:38:17 */
  assign n3606 = {n3605, n3603, n3601, n3599, n3597, n3595, n3593, n3591, n3589, n3587, n3585, n3583, n3581, n3579, n3577, n3575, n3573, n3571, n3569, n3567, n3565, n3563, n3561, n3559, n3557, n3555, n3553, n3551, n3549, n3547, n3545, n3543, n3541, n3539, n3537, n3535, n3533, n3531, n3529, n3527, n3525, n3523, n3521, n3519, n3517, n3515, n3513, n3511, n3509, n3507, n3505, n3503, n3501, n3499, n3497, n3495, n3493, n3491, n3489, n3487, n3485, n3483, n3481, n3479, n3477, n3475, n3473, n3471, n3469, n3467, n3465, n3463, n3461, n3459, n3457, n3455, n3453, n3451, n3449, n3447, n3445, n3443, n3441, n3439, n3437, n3435, n3433, n3431, n3429, n3427, n3425, n3423, n3421, n3419, n3417, n3415, n3413, n3411, n3409, n3407, n3405, n3403, n3401, n3399, n3397, n3395, n3393, n3391, n3389, n3387, n3385, n3383, n3381, n3379, n3377, n3375, n3373, n3371, n3369, n3367, n3365, n3363, n3361, n3359, n3357, n3355, n3353, n3351};
  /*# prog_mem.vhdl:52:20 */
  assign n3607 = mem[2047:1536]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3608 = n3607[n3019 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:52:20 */
  assign n3609 = mem[2047:1024]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3610 = n3609[511:0];  // trunc
  /*# prog_mem.vhdl:52:21 */
  assign n3611 = n3610[n3030 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:52:20 */
  assign n3612 = mem[2047:512]; // extract
  /*# prog_mem.vhdl:52:21 */
  assign n3613 = n3612[511:0];  // trunc
  /*# prog_mem.vhdl:52:21 */
  assign n3614 = n3613[n3041 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:52:21 */
  assign n3615 = mem[511:0];  // trunc
  /*# prog_mem.vhdl:52:21 */
  assign n3616 = n3615[n3052 * 16 +: 16]; //(Bmux)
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
  wire n2843;
  wire [1:0] n2850;
  wire [2:0] n2851;
  wire [1:0] n2852;
  wire [2:0] n2853;
  wire [1:0] n2854;
  wire [2:0] n2855;
  wire [1:0] n2856;
  wire [2:0] n2857;
  wire n2858;
  wire [15:0] n2861;
  wire [15:0] n2862;
  wire n2863;
  wire n2864;
  wire n2865;
  wire n2866;
  wire n2867;
  wire n2868;
  wire n2869;
  wire n2870;
  wire n2871;
  wire n2872;
  wire n2873;
  wire [14:0] n2874;
  wire n2875;
  wire [15:0] n2876;
  wire [5:0] n2878;
  wire [30:0] n2879;
  wire n2880;
  wire n2882;
  wire [7:0] n2883;
  wire n2885;
  wire [7:0] n2886;
  wire n2888;
  wire n2889;
  wire [15:0] n2890;
  wire [5:0] n2892;
  wire n2895;
  wire n2897;
  wire n2899;
  wire [4:0] n2900;
  reg [15:0] n2901;
  reg [5:0] n2903;
  reg n2904;
  wire [7:0] n2905;
  reg [7:0] n2906;
  wire [7:0] n2907;
  reg [7:0] n2908;
  reg n2910;
  reg n2912;
  wire [30:0] n2913;
  wire n2915;
  wire n2916;
  wire [15:0] n2918;
  wire [14:0] n2919;
  wire [15:0] n2921;
  wire [15:0] n2922;
  wire [15:0] n2923;
  wire n2926;
  wire [15:0] n2927;
  wire n2928;
  wire n2930;
  wire [15:0] n2931;
  wire [5:0] n2932;
  wire [15:0] n2933;
  wire [15:0] n2934;
  wire n2935;
  wire [15:0] n2936;
  wire [15:0] n2937;
  wire n2939;
  wire n2940;
  wire [15:0] n2942;
  wire [5:0] n2944;
  wire [15:0] n2945;
  wire [15:0] n2947;
  wire n2949;
  wire [15:0] n2950;
  wire n2952;
  wire n2955;
  reg [15:0] n2975;
  reg [2:0] n2976;
  reg [2:0] n2977;
  reg [2:0] n2978;
  reg [5:0] n2979;
  reg [15:0] n2980;
  reg [15:0] n2981;
  reg n2982;
  reg [15:0] n2983;
  reg [2:0] n2984;
  wire [15:0] n2985;
  reg [15:0] n2986;
  reg n2987;
  reg n2988;
  assign miso = n2843; //(module output)
  assign bus_addr = addr; //(module output)
  assign bus_wdat = n2975; //(module output)
  assign bus_we = we; //(module output)
  assign bus_re = re; //(module output)
  /*# host_spi.vhdl:27:12 */
  assign sck_s = n2976; // (signal)
  /*# host_spi.vhdl:27:19 */
  assign mosi_s = n2977; // (signal)
  /*# host_spi.vhdl:27:27 */
  assign cs_s = n2978; // (signal)
  /*# host_spi.vhdl:28:12 */
  assign bits = n2979; // (signal)
  /*# host_spi.vhdl:29:12 */
  assign sh_in = n2980; // (signal)
  /*# host_spi.vhdl:30:12 */
  assign sh_out = n2981; // (signal)
  /*# host_spi.vhdl:31:12 */
  assign rd = n2982; // (signal)
  /*# host_spi.vhdl:32:12 */
  assign addr = n2983; // (signal)
  /*# host_spi.vhdl:33:12 */
  assign fetch = n2984; // (signal)
  /*# host_spi.vhdl:34:12 */
  assign word = n2986; // (signal)
  /*# host_spi.vhdl:35:12 */
  assign we = n2987; // (signal)
  /*# host_spi.vhdl:35:16 */
  assign re = n2988; // (signal)
  /*# host_spi.vhdl:40:23 */
  assign n2843 = sh_out[15]; // extract
  /*# host_spi.vhdl:53:28 */
  assign n2850 = sck_s[1:0]; // extract
  /*# host_spi.vhdl:53:41 */
  assign n2851 = {n2850, sck};
  /*# host_spi.vhdl:54:29 */
  assign n2852 = mosi_s[1:0]; // extract
  /*# host_spi.vhdl:54:42 */
  assign n2853 = {n2852, mosi};
  /*# host_spi.vhdl:55:27 */
  assign n2854 = cs_s[1:0]; // extract
  /*# host_spi.vhdl:55:40 */
  assign n2855 = {n2854, cs_n};
  /*# host_spi.vhdl:58:28 */
  assign n2856 = fetch[1:0]; // extract
  /*# host_spi.vhdl:58:41 */
  assign n2857 = {n2856, re};
  /*# host_spi.vhdl:60:21 */
  assign n2858 = fetch[1]; // extract
  /*# host_spi.vhdl:65:30 */
  assign n2861 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:64:13 */
  assign n2862 = we ? n2861 : addr;
  /*# host_spi.vhdl:68:26 */
  assign n2863 = sck_s[2]; // extract
  /*# host_spi.vhdl:68:30 */
  assign n2864 = ~n2863;
  /*# host_spi.vhdl:68:45 */
  assign n2865 = sck_s[1]; // extract
  /*# host_spi.vhdl:68:36 */
  assign n2866 = n2865 & n2864;
  /*# host_spi.vhdl:69:26 */
  assign n2867 = sck_s[2]; // extract
  /*# host_spi.vhdl:69:45 */
  assign n2868 = sck_s[1]; // extract
  /*# host_spi.vhdl:69:49 */
  assign n2869 = ~n2868;
  /*# host_spi.vhdl:69:36 */
  assign n2870 = n2869 & n2867;
  /*# host_spi.vhdl:71:22 */
  assign n2871 = ~rst_n;
  /*# host_spi.vhdl:71:35 */
  assign n2872 = cs_s[1]; // extract
  /*# host_spi.vhdl:71:28 */
  assign n2873 = n2871 | n2872;
  /*# host_spi.vhdl:76:31 */
  assign n2874 = sh_in[14:0]; // extract
  /*# host_spi.vhdl:76:53 */
  assign n2875 = mosi_s[1]; // extract
  /*# host_spi.vhdl:76:45 */
  assign n2876 = {n2874, n2875};
  /*# host_spi.vhdl:78:31 */
  assign n2878 = bits + 6'b000001;
  /*# host_spi.vhdl:79:22 */
  assign n2879 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:81:34 */
  assign n2880 = n2876[7]; // extract
  /*# host_spi.vhdl:80:21 */
  assign n2882 = n2879 == 31'b0000000000000000000000000000111;
  /*# host_spi.vhdl:83:58 */
  assign n2883 = n2876[7:0]; // extract
  /*# host_spi.vhdl:82:21 */
  assign n2885 = n2879 == 31'b0000000000000000000000000001111;
  /*# host_spi.vhdl:85:57 */
  assign n2886 = n2876[7:0]; // extract
  /*# host_spi.vhdl:84:21 */
  assign n2888 = n2879 == 31'b0000000000000000000000000010111;
  /*# host_spi.vhdl:88:31 */
  assign n2889 = ~rd;
  /*# host_spi.vhdl:88:25 */
  assign n2890 = n2889 ? n2876 : n2975;
  /*# host_spi.vhdl:88:25 */
  assign n2892 = n2889 ? 6'b011000 : n2878;
  /*# host_spi.vhdl:88:25 */
  assign n2895 = n2889 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:87:21 */
  assign n2897 = n2879 == 31'b0000000000000000000000000100111;
  /*# host_spi.vhdl:93:21 */
  assign n2899 = n2879 == 31'b0000000000000000000000000101111;
  /*# host_spi.vhdl:79:17 */
  assign n2900 = {n2899, n2897, n2888, n2885, n2882};
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2901 = n2975;
      5'b01000: n2901 = n2890;
      5'b00100: n2901 = n2975;
      5'b00010: n2901 = n2975;
      5'b00001: n2901 = n2975;
      default: n2901 = n2975;
    endcase
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2903 = 6'b100000;
      5'b01000: n2903 = n2892;
      5'b00100: n2903 = n2878;
      5'b00010: n2903 = n2878;
      5'b00001: n2903 = n2878;
      default: n2903 = n2878;
    endcase
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2904 = rd;
      5'b01000: n2904 = rd;
      5'b00100: n2904 = rd;
      5'b00010: n2904 = rd;
      5'b00001: n2904 = n2880;
      default: n2904 = rd;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n2905 = n2862[7:0]; // extract
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2906 = n2905;
      5'b01000: n2906 = n2905;
      5'b00100: n2906 = n2886;
      5'b00010: n2906 = n2905;
      5'b00001: n2906 = n2905;
      default: n2906 = n2905;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n2907 = n2862[15:8]; // extract
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2908 = n2907;
      5'b01000: n2908 = n2907;
      5'b00100: n2908 = n2907;
      5'b00010: n2908 = n2883;
      5'b00001: n2908 = n2907;
      default: n2908 = n2907;
    endcase
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2910 = 1'b0;
      5'b01000: n2910 = n2895;
      5'b00100: n2910 = 1'b0;
      5'b00010: n2910 = 1'b0;
      5'b00001: n2910 = 1'b0;
      default: n2910 = 1'b0;
    endcase
  /*# host_spi.vhdl:79:17 */
  always @*
    case (n2900)
      5'b10000: n2912 = 1'b0;
      5'b01000: n2912 = 1'b0;
      5'b00100: n2912 = rd;
      5'b00010: n2912 = 1'b0;
      5'b00001: n2912 = 1'b0;
      default: n2912 = 1'b0;
    endcase
  /*# host_spi.vhdl:99:38 */
  assign n2913 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:99:38 */
  assign n2915 = n2913 == 31'b0000000000000000000000000100000;
  /*# host_spi.vhdl:99:29 */
  assign n2916 = n2915 & rd;
  /*# host_spi.vhdl:102:36 */
  assign n2918 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:105:37 */
  assign n2919 = sh_out[14:0]; // extract
  /*# host_spi.vhdl:105:51 */
  assign n2921 = {n2919, 1'b0};
  /*# host_spi.vhdl:99:17 */
  assign n2922 = n2916 ? word : n2921;
  /*# host_spi.vhdl:98:13 */
  assign n2923 = n2928 ? n2918 : n2862;
  /*# host_spi.vhdl:99:17 */
  assign n2926 = n2916 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:98:13 */
  assign n2927 = n2870 ? n2922 : sh_out;
  /*# host_spi.vhdl:98:13 */
  assign n2928 = n2916 & n2870;
  /*# host_spi.vhdl:98:13 */
  assign n2930 = n2870 ? n2926 : 1'b0;
  /*# host_spi.vhdl:75:13 */
  assign n2931 = n2866 ? n2901 : n2975;
  /*# host_spi.vhdl:75:13 */
  assign n2932 = n2866 ? n2903 : bits;
  /*# host_spi.vhdl:75:13 */
  assign n2933 = n2866 ? n2876 : sh_in;
  /*# host_spi.vhdl:75:13 */
  assign n2934 = n2866 ? sh_out : n2927;
  /*# host_spi.vhdl:75:13 */
  assign n2935 = n2866 ? n2904 : rd;
  /*# host_spi.vhdl:75:13 */
  assign n2936 = {n2908, n2906};
  /*# host_spi.vhdl:75:13 */
  assign n2937 = n2866 ? n2936 : n2923;
  /*# host_spi.vhdl:75:13 */
  assign n2939 = n2866 ? n2910 : 1'b0;
  /*# host_spi.vhdl:75:13 */
  assign n2940 = n2866 ? n2912 : n2930;
  /*# host_spi.vhdl:71:13 */
  assign n2942 = n2873 ? n2975 : n2931;
  /*# host_spi.vhdl:71:13 */
  assign n2944 = n2873 ? 6'b000000 : n2932;
  /*# host_spi.vhdl:71:13 */
  assign n2945 = n2873 ? sh_in : n2933;
  /*# host_spi.vhdl:71:13 */
  assign n2947 = n2873 ? 16'b0000000000000000 : n2934;
  /*# host_spi.vhdl:71:13 */
  assign n2949 = n2873 ? 1'b0 : n2935;
  /*# host_spi.vhdl:71:13 */
  assign n2950 = n2873 ? n2862 : n2937;
  /*# host_spi.vhdl:71:13 */
  assign n2952 = n2873 ? 1'b0 : n2939;
  /*# host_spi.vhdl:71:13 */
  assign n2955 = n2873 ? 1'b0 : n2940;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2975 <= n2942;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2976 <= n2851;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2977 <= n2853;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2978 <= n2855;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2979 <= n2944;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2980 <= n2945;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2981 <= n2947;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2982 <= n2949;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2983 <= n2950;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2984 <= n2857;
  /*# host_spi.vhdl:52:9 */
  assign n2985 = n2858 ? bus_rdat : word;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2986 <= n2985;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2987 <= n2952;
  /*# host_spi.vhdl:52:9 */
  always @(posedge clk)
    n2988 <= n2955;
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
  wire [15:0] reg_dat;
  wire [15:0] scratch;
  wire prog_sel;
  wire [23:0] pc_arr;
  wire [63:0] instr_arr;
  wire [23:0] prog_raddr;
  wire [3:0] pair_v;
  wire [31:0] pin_out;
  wire [31:0] pin_dir;
  wire [31:0] pin_od;
  wire [31:0] pad;
  wire [31:0] s1;
  wire [31:0] s2;
  wire [31:0] s3;
  wire [1:0] rst_q;
  wire rst;
  wire [47:0] tb;
  wire [31:0] tb24;
  wire [7:0] irq;
  wire [583:0] cfg;
  wire [3:0] enable;
  wire [3:0] restart;
  wire [23:0] start_pc;
  wire [127:0] om;
  wire [127:0] ov;
  wire [127:0] dm;
  wire [127:0] dv;
  wire [31:0] iset;
  wire [31:0] iclr;
  wire [3:0] tx_push;
  wire [3:0] rx_pop;
  wire [63:0] tx_lo;
  wire [31:0] tx_word;
  wire [127:0] rx_data;
  wire [11:0] tx_lvl;
  wire [11:0] rx_lvl;
  wire [23:0] pc_dbg;
  wire [3:0] f_dbg;
  wire [63:0] rx_hold;
  wire [191:0] snap;
  wire [15:0] code;
  wire [15:0] hits;
  wire armed;
  wire ev;
  wire [39:0] grp;
  wire n4;
  wire n6;
  wire [1:0] n8;
  wire n13;
  wire n14;
  wire n15;
  wire n16;
  wire [7:0] n23;
  wire n25;
  wire n26;
  wire [5:0] n28;
  wire n29;
  wire n30;
  wire n31;
  wire n32;
  wire [1:0] n33;
  wire [30:0] n34;
  wire [31:0] n35;
  wire n37;
  wire n38;
  wire [5:0] n39;
  wire [5:0] n40;
  wire n41;
  wire [5:0] n42;
  wire n43;
  wire n44;
  wire n45;
  wire n46;
  wire [1:0] n47;
  wire [30:0] n48;
  wire [31:0] n49;
  wire n51;
  wire n52;
  wire [5:0] n53;
  wire [5:0] n54;
  wire n55;
  wire [5:0] n56;
  wire n57;
  wire n58;
  wire n59;
  wire n60;
  wire [1:0] n61;
  wire [30:0] n62;
  wire [31:0] n63;
  wire n65;
  wire n66;
  wire [5:0] n67;
  wire [5:0] n68;
  wire n69;
  wire [5:0] n70;
  wire n71;
  wire n72;
  wire n73;
  wire n74;
  wire [1:0] n75;
  wire [30:0] n76;
  wire [31:0] n77;
  wire n79;
  wire n80;
  wire [5:0] n81;
  wire [5:0] n82;
  wire n83;
  wire n84;
  wire [7:0] n85;
  wire [3:0] n89;
  localparam [31:0] n90 = 32'b00000000000000000000000000000000;
  wire [5:0] n92;
  wire [13:0] n94;
  wire [31:0] n95;
  wire [23:0] n98;
  wire [31:0] n100;
  wire [5:0] \eng_g[0]_u_eng.pc_out ;
  wire [31:0] \eng_g[0]_u_eng.out_mask ;
  wire [31:0] \eng_g[0]_u_eng.out_val ;
  wire [31:0] \eng_g[0]_u_eng.dir_mask ;
  wire [31:0] \eng_g[0]_u_eng.dir_val ;
  wire [7:0] \eng_g[0]_u_eng.irq_set ;
  wire [7:0] \eng_g[0]_u_eng.irq_clr ;
  wire [2:0] \eng_g[0]_u_eng.tx_level ;
  wire [31:0] \eng_g[0]_u_eng.rx_data ;
  wire [2:0] \eng_g[0]_u_eng.rx_level ;
  wire [5:0] \eng_g[0]_u_eng.pc_dbg ;
  wire \eng_g[0]_u_eng.f_dbg ;
  wire [4:0] n102;
  wire [4:0] n103;
  wire [4:0] n104;
  wire [4:0] n105;
  wire [4:0] n106;
  wire [5:0] n107;
  wire [2:0] n108;
  wire [1:0] n109;
  wire n110;
  wire n111;
  wire n112;
  wire n113;
  wire [5:0] n114;
  wire [5:0] n115;
  wire [5:0] n116;
  wire [5:0] n117;
  wire [31:0] n118;
  wire [31:0] n119;
  wire n120;
  wire n121;
  wire n122;
  wire n123;
  wire n124;
  wire n125;
  wire [2:0] n126;
  wire n127;
  wire [3:0] n128;
  wire [3:0] n129;
  wire n130;
  wire n131;
  wire [5:0] n132;
  wire [15:0] n134;
  wire n141;
  wire n143;
  wire [5:0] \eng_g[1]_u_eng.pc_out ;
  wire [31:0] \eng_g[1]_u_eng.out_mask ;
  wire [31:0] \eng_g[1]_u_eng.out_val ;
  wire [31:0] \eng_g[1]_u_eng.dir_mask ;
  wire [31:0] \eng_g[1]_u_eng.dir_val ;
  wire [7:0] \eng_g[1]_u_eng.irq_set ;
  wire [7:0] \eng_g[1]_u_eng.irq_clr ;
  wire [2:0] \eng_g[1]_u_eng.tx_level ;
  wire [31:0] \eng_g[1]_u_eng.rx_data ;
  wire [2:0] \eng_g[1]_u_eng.rx_level ;
  wire [5:0] \eng_g[1]_u_eng.pc_dbg ;
  wire \eng_g[1]_u_eng.f_dbg ;
  wire [4:0] n149;
  wire [4:0] n150;
  wire [4:0] n151;
  wire [4:0] n152;
  wire [4:0] n153;
  wire [5:0] n154;
  wire [2:0] n155;
  wire [1:0] n156;
  wire n157;
  wire n158;
  wire n159;
  wire n160;
  wire [5:0] n161;
  wire [5:0] n162;
  wire [5:0] n163;
  wire [5:0] n164;
  wire [31:0] n165;
  wire [31:0] n166;
  wire n167;
  wire n168;
  wire n169;
  wire n170;
  wire n171;
  wire n172;
  wire [2:0] n173;
  wire n174;
  wire [3:0] n175;
  wire [3:0] n176;
  wire n177;
  wire n178;
  wire [5:0] n179;
  wire [15:0] n181;
  wire n188;
  wire n190;
  wire [5:0] \eng_g[2]_u_eng.pc_out ;
  wire [31:0] \eng_g[2]_u_eng.out_mask ;
  wire [31:0] \eng_g[2]_u_eng.out_val ;
  wire [31:0] \eng_g[2]_u_eng.dir_mask ;
  wire [31:0] \eng_g[2]_u_eng.dir_val ;
  wire [7:0] \eng_g[2]_u_eng.irq_set ;
  wire [7:0] \eng_g[2]_u_eng.irq_clr ;
  wire [2:0] \eng_g[2]_u_eng.tx_level ;
  wire [31:0] \eng_g[2]_u_eng.rx_data ;
  wire [2:0] \eng_g[2]_u_eng.rx_level ;
  wire [5:0] \eng_g[2]_u_eng.pc_dbg ;
  wire \eng_g[2]_u_eng.f_dbg ;
  wire [4:0] n196;
  wire [4:0] n197;
  wire [4:0] n198;
  wire [4:0] n199;
  wire [4:0] n200;
  wire [5:0] n201;
  wire [2:0] n202;
  wire [1:0] n203;
  wire n204;
  wire n205;
  wire n206;
  wire n207;
  wire [5:0] n208;
  wire [5:0] n209;
  wire [5:0] n210;
  wire [5:0] n211;
  wire [31:0] n212;
  wire [31:0] n213;
  wire n214;
  wire n215;
  wire n216;
  wire n217;
  wire n218;
  wire n219;
  wire [2:0] n220;
  wire n221;
  wire [3:0] n222;
  wire [3:0] n223;
  wire n224;
  wire n225;
  wire [5:0] n226;
  wire [15:0] n228;
  wire n235;
  wire n237;
  wire [5:0] \eng_g[3]_u_eng.pc_out ;
  wire [31:0] \eng_g[3]_u_eng.out_mask ;
  wire [31:0] \eng_g[3]_u_eng.out_val ;
  wire [31:0] \eng_g[3]_u_eng.dir_mask ;
  wire [31:0] \eng_g[3]_u_eng.dir_val ;
  wire [7:0] \eng_g[3]_u_eng.irq_set ;
  wire [7:0] \eng_g[3]_u_eng.irq_clr ;
  wire [2:0] \eng_g[3]_u_eng.tx_level ;
  wire [31:0] \eng_g[3]_u_eng.rx_data ;
  wire [2:0] \eng_g[3]_u_eng.rx_level ;
  wire [5:0] \eng_g[3]_u_eng.pc_dbg ;
  wire \eng_g[3]_u_eng.f_dbg ;
  wire [4:0] n243;
  wire [4:0] n244;
  wire [4:0] n245;
  wire [4:0] n246;
  wire [4:0] n247;
  wire [5:0] n248;
  wire [2:0] n249;
  wire [1:0] n250;
  wire n251;
  wire n252;
  wire n253;
  wire n254;
  wire [5:0] n255;
  wire [5:0] n256;
  wire [5:0] n257;
  wire [5:0] n258;
  wire [31:0] n259;
  wire [31:0] n260;
  wire n261;
  wire n262;
  wire n263;
  wire n264;
  wire n265;
  wire n266;
  wire [2:0] n267;
  wire n268;
  wire [3:0] n269;
  wire [3:0] n270;
  wire n271;
  wire n272;
  wire [5:0] n273;
  wire [15:0] n275;
  wire n282;
  wire n284;
  wire [1:0] n289;
  wire [1:0] n292;
  wire [31:0] n295;
  wire [7:0] n303;
  wire n305;
  wire n306;
  wire n307;
  wire n308;
  wire [1:0] n309;
  wire [30:0] n310;
  wire [31:0] n311;
  wire n314;
  wire [31:0] n320;
  wire [31:0] n326;
  wire n328;
  wire [4:0] n329;
  wire [30:0] n330;
  wire n332;
  wire n333;
  wire [1:0] n334;
  localparam [3:0] n336 = 4'b0000;
  wire [3:0] n340;
  wire [4:0] n341;
  wire [30:0] n342;
  wire n344;
  wire n345;
  wire [1:0] n346;
  localparam [3:0] n348 = 4'b0000;
  wire [3:0] n352;
  wire [4:0] n353;
  wire [30:0] n354;
  wire n356;
  wire n357;
  wire [1:0] n358;
  wire n360;
  localparam [3:0] n361 = 4'b0000;
  wire [3:0] n364;
  wire [3:0] n366;
  wire [3:0] n369;
  wire [3:0] n372;
  wire n381;
  wire [47:0] n384;
  wire [31:0] n385;
  wire [31:0] n386;
  wire [31:0] n387;
  wire [31:0] n388;
  wire [31:0] n389;
  wire [31:0] n390;
  wire [31:0] n391;
  wire [31:0] n392;
  wire [31:0] n393;
  wire [31:0] n394;
  wire [31:0] n395;
  wire [31:0] n396;
  wire [31:0] n397;
  wire [31:0] n398;
  wire [7:0] n399;
  wire [7:0] n400;
  wire [31:0] n401;
  wire [31:0] n402;
  wire [31:0] n403;
  wire [31:0] n404;
  wire [31:0] n405;
  wire [31:0] n406;
  wire [31:0] n407;
  wire [31:0] n408;
  wire [31:0] n409;
  wire [31:0] n410;
  wire [31:0] n411;
  wire [31:0] n412;
  wire [31:0] n413;
  wire [31:0] n414;
  wire [7:0] n415;
  wire [7:0] n416;
  wire [31:0] n417;
  wire [31:0] n418;
  wire [31:0] n419;
  wire [31:0] n420;
  wire [31:0] n421;
  wire [31:0] n422;
  wire [31:0] n423;
  wire [31:0] n424;
  wire [31:0] n425;
  wire [31:0] n426;
  wire [31:0] n427;
  wire [31:0] n428;
  wire [31:0] n429;
  wire [31:0] n430;
  wire [7:0] n431;
  wire [7:0] n432;
  wire [31:0] n433;
  wire [31:0] n434;
  wire [31:0] n435;
  wire [31:0] n436;
  wire [31:0] n437;
  wire [31:0] n438;
  wire [31:0] n439;
  wire [31:0] n440;
  wire [31:0] n441;
  wire [31:0] n442;
  wire [31:0] n443;
  wire [31:0] n444;
  wire [31:0] n445;
  wire [31:0] n446;
  wire [7:0] n447;
  wire [7:0] n448;
  wire [7:0] n449;
  wire [7:0] n450;
  wire [7:0] n451;
  wire [7:0] n452;
  wire [7:0] n453;
  wire [7:0] n454;
  wire [7:0] n455;
  wire [7:0] n456;
  wire [7:0] n457;
  wire [7:0] n458;
  wire [7:0] n459;
  wire [7:0] n460;
  wire [30:0] n461;
  wire n463;
  wire n465;
  wire [1:0] n466;
  wire n468;
  wire n470;
  wire [1:0] n471;
  wire n473;
  wire n475;
  wire [1:0] n476;
  wire n478;
  wire [3:0] n479;
  wire n481;
  wire [7:0] n482;
  reg [15:0] n483;
  wire [15:0] n484;
  reg [15:0] n485;
  wire [1:0] n486;
  reg [1:0] n487;
  reg [3:0] n488;
  wire [15:0] n489;
  reg [15:0] n490;
  wire [1:0] n491;
  reg [1:0] n492;
  wire [15:0] n493;
  reg [15:0] n494;
  wire [1:0] n495;
  reg [1:0] n496;
  wire [7:0] n502;
  wire n504;
  wire n505;
  wire n506;
  wire n507;
  wire [1:0] n508;
  wire [30:0] n509;
  wire [31:0] n510;
  wire n513;
  wire [31:0] n519;
  wire [31:0] n525;
  wire n527;
  wire [4:0] n528;
  wire [30:0] n529;
  wire [1:0] n530;
  wire n532;
  wire [1:0] n534;
  wire [1:0] n536;
  wire [5:0] n538;
  wire n541;
  wire [1:0] n542;
  wire [1:0] n544;
  wire [4:0] n546;
  wire [1:0] n548;
  wire [1:0] n550;
  wire [4:0] n552;
  wire [1:0] n554;
  wire [1:0] n556;
  wire [5:0] n558;
  wire n561;
  wire [1:0] n562;
  wire [1:0] n564;
  wire [4:0] n566;
  wire [1:0] n568;
  wire [1:0] n570;
  wire [2:0] n572;
  wire [1:0] n574;
  wire [1:0] n576;
  wire [4:0] n578;
  wire [1:0] n580;
  wire [1:0] n582;
  wire [1:0] n584;
  wire n587;
  wire [1:0] n588;
  wire [1:0] n590;
  wire n592;
  wire [1:0] n594;
  wire [1:0] n596;
  wire n598;
  wire [1:0] n600;
  wire [1:0] n602;
  wire n604;
  wire [1:0] n606;
  wire [1:0] n608;
  wire n610;
  wire [1:0] n612;
  wire [1:0] n614;
  wire [4:0] n616;
  wire n619;
  wire [1:0] n620;
  wire [1:0] n622;
  wire [5:0] n624;
  wire [1:0] n626;
  wire [1:0] n628;
  wire [5:0] n630;
  wire n633;
  wire [1:0] n634;
  wire [1:0] n636;
  wire [5:0] n638;
  wire [1:0] n640;
  wire [1:0] n642;
  wire [5:0] n644;
  wire n647;
  wire [1:0] n648;
  wire [1:0] n650;
  wire n654;
  wire [1:0] n655;
  wire [1:0] n657;
  wire n661;
  wire [1:0] n662;
  wire [1:0] n664;
  wire n668;
  wire [1:0] n669;
  wire [1:0] n671;
  wire n675;
  wire [1:0] n676;
  wire [1:0] n678;
  wire n682;
  wire [1:0] n683;
  wire [1:0] n685;
  wire n687;
  wire [1:0] n689;
  wire [1:0] n691;
  wire n693;
  wire [1:0] n695;
  wire [1:0] n697;
  wire n699;
  wire [1:0] n701;
  wire [1:0] n703;
  wire n705;
  wire [1:0] n707;
  wire [1:0] n709;
  wire n711;
  wire [1:0] n713;
  wire [1:0] n715;
  wire n717;
  wire [1:0] n719;
  wire [1:0] n721;
  wire [2:0] n723;
  wire n726;
  wire [1:0] n727;
  wire [1:0] n729;
  wire [3:0] n731;
  wire [1:0] n733;
  wire [1:0] n735;
  wire [3:0] n737;
  wire [1:0] n739;
  wire [1:0] n741;
  wire n743;
  wire n746;
  wire [12:0] n747;
  reg [583:0] n748;
  reg [3:0] n749;
  reg [23:0] n750;
  reg [63:0] n751;
  wire [3:0] n753;
  wire [17:0] n757;
  wire [17:0] n758;
  wire [17:0] n759;
  wire n760;
  wire n762;
  wire n763;
  wire [17:0] n764;
  wire [17:0] n765;
  wire [17:0] n766;
  wire [13:0] n767;
  wire [17:0] n768;
  wire [17:0] n769;
  wire [17:0] n770;
  wire [13:0] n771;
  wire [31:0] n773;
  wire [31:0] n774;
  wire n777;
  wire n785;
  wire [4:0] n788;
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
  wire n870;
  wire [4:0] n872;
  wire [4:0] n873;
  wire n874;
  wire [4:0] n876;
  wire [4:0] n877;
  wire n878;
  wire [4:0] n880;
  wire [4:0] n881;
  wire n889;
  wire [4:0] n892;
  wire n894;
  wire [4:0] n896;
  wire [4:0] n897;
  wire n898;
  wire [4:0] n900;
  wire [4:0] n901;
  wire n902;
  wire [4:0] n904;
  wire [4:0] n905;
  wire n906;
  wire [4:0] n908;
  wire [4:0] n909;
  wire n910;
  wire [4:0] n912;
  wire [4:0] n913;
  wire n914;
  wire [4:0] n916;
  wire [4:0] n917;
  wire n918;
  wire [4:0] n920;
  wire [4:0] n921;
  wire n922;
  wire [4:0] n924;
  wire [4:0] n925;
  wire n926;
  wire [4:0] n928;
  wire [4:0] n929;
  wire n930;
  wire [4:0] n932;
  wire [4:0] n933;
  wire n934;
  wire [4:0] n936;
  wire [4:0] n937;
  wire n938;
  wire [4:0] n940;
  wire [4:0] n941;
  wire n942;
  wire [4:0] n944;
  wire [4:0] n945;
  wire n946;
  wire [4:0] n948;
  wire [4:0] n949;
  wire n950;
  wire [4:0] n952;
  wire [4:0] n953;
  wire n954;
  wire [4:0] n956;
  wire [4:0] n957;
  wire n958;
  wire [4:0] n960;
  wire [4:0] n961;
  wire n962;
  wire [4:0] n964;
  wire [4:0] n965;
  wire n966;
  wire [4:0] n968;
  wire [4:0] n969;
  wire n970;
  wire [4:0] n972;
  wire [4:0] n973;
  wire n974;
  wire [4:0] n976;
  wire [4:0] n977;
  wire n978;
  wire [4:0] n980;
  wire [4:0] n981;
  wire n982;
  wire [4:0] n984;
  wire [4:0] n985;
  wire n993;
  wire [4:0] n996;
  wire n998;
  wire [4:0] n1000;
  wire [4:0] n1001;
  wire n1002;
  wire [4:0] n1004;
  wire [4:0] n1005;
  wire n1006;
  wire [4:0] n1008;
  wire [4:0] n1009;
  wire n1010;
  wire [4:0] n1012;
  wire [4:0] n1013;
  wire n1014;
  wire [4:0] n1016;
  wire [4:0] n1017;
  wire n1018;
  wire [4:0] n1020;
  wire [4:0] n1021;
  wire n1022;
  wire [4:0] n1024;
  wire [4:0] n1025;
  wire n1026;
  wire [4:0] n1028;
  wire [4:0] n1029;
  wire n1030;
  wire [4:0] n1032;
  wire [4:0] n1033;
  wire n1034;
  wire [4:0] n1036;
  wire [4:0] n1037;
  wire n1038;
  wire [4:0] n1040;
  wire [4:0] n1041;
  wire n1042;
  wire [4:0] n1044;
  wire [4:0] n1045;
  wire n1046;
  wire [4:0] n1048;
  wire [4:0] n1049;
  wire n1050;
  wire [4:0] n1052;
  wire [4:0] n1053;
  wire n1054;
  wire [4:0] n1056;
  wire [4:0] n1057;
  wire n1058;
  wire [4:0] n1060;
  wire [4:0] n1061;
  wire n1062;
  wire [4:0] n1064;
  wire [4:0] n1065;
  wire n1066;
  wire [4:0] n1068;
  wire [4:0] n1069;
  wire n1070;
  wire [4:0] n1072;
  wire [4:0] n1073;
  wire n1074;
  wire [4:0] n1076;
  wire [4:0] n1077;
  wire n1078;
  wire [4:0] n1080;
  wire [4:0] n1081;
  wire n1082;
  wire [4:0] n1084;
  wire [4:0] n1085;
  wire n1086;
  wire [4:0] n1088;
  wire [4:0] n1089;
  wire n1097;
  wire [4:0] n1100;
  wire n1102;
  wire [4:0] n1104;
  wire [4:0] n1105;
  wire n1106;
  wire [4:0] n1108;
  wire [4:0] n1109;
  wire n1110;
  wire [4:0] n1112;
  wire [4:0] n1113;
  wire n1114;
  wire [4:0] n1116;
  wire [4:0] n1117;
  wire n1118;
  wire [4:0] n1120;
  wire [4:0] n1121;
  wire n1122;
  wire [4:0] n1124;
  wire [4:0] n1125;
  wire n1126;
  wire [4:0] n1128;
  wire [4:0] n1129;
  wire n1130;
  wire [4:0] n1132;
  wire [4:0] n1133;
  wire n1134;
  wire [4:0] n1136;
  wire [4:0] n1137;
  wire n1138;
  wire [4:0] n1140;
  wire [4:0] n1141;
  wire n1142;
  wire [4:0] n1144;
  wire [4:0] n1145;
  wire n1146;
  wire [4:0] n1148;
  wire [4:0] n1149;
  wire n1150;
  wire [4:0] n1152;
  wire [4:0] n1153;
  wire n1154;
  wire [4:0] n1156;
  wire [4:0] n1157;
  wire n1158;
  wire [4:0] n1160;
  wire [4:0] n1161;
  wire n1162;
  wire [4:0] n1164;
  wire [4:0] n1165;
  wire n1166;
  wire [4:0] n1168;
  wire [4:0] n1169;
  wire n1170;
  wire [4:0] n1172;
  wire [4:0] n1173;
  wire n1174;
  wire [4:0] n1176;
  wire [4:0] n1177;
  wire n1178;
  wire [4:0] n1180;
  wire [4:0] n1181;
  wire n1182;
  wire [4:0] n1184;
  wire [4:0] n1185;
  wire n1186;
  wire [4:0] n1188;
  wire [4:0] n1189;
  wire n1190;
  wire [4:0] n1192;
  wire [4:0] n1193;
  wire n1201;
  wire [4:0] n1204;
  wire n1206;
  wire [4:0] n1208;
  wire [4:0] n1209;
  wire n1210;
  wire [4:0] n1212;
  wire [4:0] n1213;
  wire n1214;
  wire [4:0] n1216;
  wire [4:0] n1217;
  wire n1218;
  wire [4:0] n1220;
  wire [4:0] n1221;
  wire n1222;
  wire [4:0] n1224;
  wire [4:0] n1225;
  wire n1226;
  wire [4:0] n1228;
  wire [4:0] n1229;
  wire n1230;
  wire [4:0] n1232;
  wire [4:0] n1233;
  wire n1234;
  wire [4:0] n1236;
  wire [4:0] n1237;
  wire n1238;
  wire [4:0] n1240;
  wire [4:0] n1241;
  wire n1242;
  wire [4:0] n1244;
  wire [4:0] n1245;
  wire n1246;
  wire [4:0] n1248;
  wire [4:0] n1249;
  wire n1250;
  wire [4:0] n1252;
  wire [4:0] n1253;
  wire n1254;
  wire [4:0] n1256;
  wire [4:0] n1257;
  wire n1258;
  wire [4:0] n1260;
  wire [4:0] n1261;
  wire n1262;
  wire [4:0] n1264;
  wire [4:0] n1265;
  wire n1266;
  wire [4:0] n1268;
  wire [4:0] n1269;
  wire n1270;
  wire [4:0] n1272;
  wire [4:0] n1273;
  wire n1274;
  wire [4:0] n1276;
  wire [4:0] n1277;
  wire n1278;
  wire [4:0] n1280;
  wire [4:0] n1281;
  wire n1282;
  wire [4:0] n1284;
  wire [4:0] n1285;
  wire n1286;
  wire [4:0] n1288;
  wire [4:0] n1289;
  wire n1290;
  wire [4:0] n1292;
  wire [4:0] n1293;
  wire n1294;
  wire [4:0] n1296;
  wire [4:0] n1297;
  wire n1305;
  wire [4:0] n1308;
  wire n1310;
  wire [4:0] n1312;
  wire [4:0] n1313;
  wire n1314;
  wire [4:0] n1316;
  wire [4:0] n1317;
  wire n1318;
  wire [4:0] n1320;
  wire [4:0] n1321;
  wire n1322;
  wire [4:0] n1324;
  wire [4:0] n1325;
  wire n1326;
  wire [4:0] n1328;
  wire [4:0] n1329;
  wire n1330;
  wire [4:0] n1332;
  wire [4:0] n1333;
  wire n1334;
  wire [4:0] n1336;
  wire [4:0] n1337;
  wire n1338;
  wire [4:0] n1340;
  wire [4:0] n1341;
  wire n1342;
  wire [4:0] n1344;
  wire [4:0] n1345;
  wire n1346;
  wire [4:0] n1348;
  wire [4:0] n1349;
  wire n1350;
  wire [4:0] n1352;
  wire [4:0] n1353;
  wire n1354;
  wire [4:0] n1356;
  wire [4:0] n1357;
  wire n1358;
  wire [4:0] n1360;
  wire [4:0] n1361;
  wire n1362;
  wire [4:0] n1364;
  wire [4:0] n1365;
  wire n1366;
  wire [4:0] n1368;
  wire [4:0] n1369;
  wire n1370;
  wire [4:0] n1372;
  wire [4:0] n1373;
  wire n1374;
  wire [4:0] n1376;
  wire [4:0] n1377;
  wire n1378;
  wire [4:0] n1380;
  wire [4:0] n1381;
  wire n1382;
  wire [4:0] n1384;
  wire [4:0] n1385;
  wire n1386;
  wire [4:0] n1388;
  wire [4:0] n1389;
  wire n1390;
  wire [4:0] n1392;
  wire [4:0] n1393;
  wire n1394;
  wire [4:0] n1396;
  wire [4:0] n1397;
  wire n1398;
  wire [4:0] n1400;
  wire [4:0] n1401;
  wire n1409;
  wire [4:0] n1412;
  wire n1414;
  wire [4:0] n1416;
  wire [4:0] n1417;
  wire n1418;
  wire [4:0] n1420;
  wire [4:0] n1421;
  wire n1422;
  wire [4:0] n1424;
  wire [4:0] n1425;
  wire n1426;
  wire [4:0] n1428;
  wire [4:0] n1429;
  wire n1430;
  wire [4:0] n1432;
  wire [4:0] n1433;
  wire n1434;
  wire [4:0] n1436;
  wire [4:0] n1437;
  wire n1438;
  wire [4:0] n1440;
  wire [4:0] n1441;
  wire n1442;
  wire [4:0] n1444;
  wire [4:0] n1445;
  wire n1446;
  wire [4:0] n1448;
  wire [4:0] n1449;
  wire n1450;
  wire [4:0] n1452;
  wire [4:0] n1453;
  wire n1454;
  wire [4:0] n1456;
  wire [4:0] n1457;
  wire n1458;
  wire [4:0] n1460;
  wire [4:0] n1461;
  wire n1462;
  wire [4:0] n1464;
  wire [4:0] n1465;
  wire n1466;
  wire [4:0] n1468;
  wire [4:0] n1469;
  wire n1470;
  wire [4:0] n1472;
  wire [4:0] n1473;
  wire n1474;
  wire [4:0] n1476;
  wire [4:0] n1477;
  wire n1478;
  wire [4:0] n1480;
  wire [4:0] n1481;
  wire n1482;
  wire [4:0] n1484;
  wire [4:0] n1485;
  wire n1486;
  wire [4:0] n1488;
  wire [4:0] n1489;
  wire n1490;
  wire [4:0] n1492;
  wire [4:0] n1493;
  wire n1494;
  wire [4:0] n1496;
  wire [4:0] n1497;
  wire n1498;
  wire [4:0] n1500;
  wire [4:0] n1501;
  wire n1502;
  wire [4:0] n1504;
  wire [4:0] n1505;
  wire n1513;
  wire [4:0] n1516;
  wire n1518;
  wire [4:0] n1520;
  wire [4:0] n1521;
  wire n1522;
  wire [4:0] n1524;
  wire [4:0] n1525;
  wire n1526;
  wire [4:0] n1528;
  wire [4:0] n1529;
  wire n1530;
  wire [4:0] n1532;
  wire [4:0] n1533;
  wire n1534;
  wire [4:0] n1536;
  wire [4:0] n1537;
  wire n1538;
  wire [4:0] n1540;
  wire [4:0] n1541;
  wire n1542;
  wire [4:0] n1544;
  wire [4:0] n1545;
  wire n1546;
  wire [4:0] n1548;
  wire [4:0] n1549;
  wire n1550;
  wire [4:0] n1552;
  wire [4:0] n1553;
  wire n1554;
  wire [4:0] n1556;
  wire [4:0] n1557;
  wire n1558;
  wire [4:0] n1560;
  wire [4:0] n1561;
  wire n1562;
  wire [4:0] n1564;
  wire [4:0] n1565;
  wire n1566;
  wire [4:0] n1568;
  wire [4:0] n1569;
  wire n1570;
  wire [4:0] n1572;
  wire [4:0] n1573;
  wire n1574;
  wire [4:0] n1576;
  wire [4:0] n1577;
  wire n1578;
  wire [4:0] n1580;
  wire [4:0] n1581;
  wire n1582;
  wire [4:0] n1584;
  wire [4:0] n1585;
  wire n1586;
  wire [4:0] n1588;
  wire [4:0] n1589;
  wire n1590;
  wire [4:0] n1592;
  wire [4:0] n1593;
  wire n1594;
  wire [4:0] n1596;
  wire [4:0] n1597;
  wire n1598;
  wire [4:0] n1600;
  wire [4:0] n1601;
  wire n1602;
  wire [4:0] n1604;
  wire [4:0] n1605;
  wire n1606;
  wire [4:0] n1608;
  wire [4:0] n1609;
  wire n1611;
  wire n1614;
  wire [39:0] n1615;
  wire [39:0] n1616;
  wire n1618;
  wire n1620;
  wire [39:0] n1622;
  wire [4:0] n1623;
  wire [15:0] n1624;
  wire [4:0] n1625;
  wire [15:0] n1626;
  wire [15:0] n1627;
  wire [4:0] n1628;
  wire [15:0] n1629;
  wire [15:0] n1630;
  wire [4:0] n1631;
  wire [15:0] n1632;
  wire [15:0] n1633;
  wire [4:0] n1634;
  wire [15:0] n1635;
  wire [15:0] n1636;
  wire [4:0] n1637;
  wire [15:0] n1638;
  wire [15:0] n1639;
  wire [4:0] n1640;
  wire [15:0] n1641;
  wire [15:0] n1642;
  wire [4:0] n1643;
  wire [15:0] n1644;
  wire [15:0] n1645;
  wire [15:0] n1647;
  wire [1:0] n1650;
  wire [1:0] n1653;
  wire [15:0] n1657;
  wire [30:0] n1659;
  wire n1661;
  wire n1663;
  wire n1665;
  wire n1667;
  wire [15:0] n1668;
  wire n1670;
  wire [1:0] n1671;
  wire [15:0] n1673;
  wire n1675;
  wire [15:0] n1676;
  wire n1678;
  wire [1:0] n1679;
  wire [15:0] n1681;
  wire n1683;
  wire [15:0] n1685;
  wire n1687;
  wire [8:0] n1688;
  reg [15:0] n1690;
  wire [7:0] n1696;
  wire n1698;
  wire n1699;
  wire n1700;
  wire n1701;
  wire [1:0] n1702;
  wire [30:0] n1703;
  wire [31:0] n1704;
  wire n1707;
  wire [31:0] n1713;
  wire [31:0] n1719;
  wire n1721;
  wire [4:0] n1722;
  wire [30:0] n1723;
  wire [1:0] n1724;
  wire [1:0] n1726;
  wire [14:0] n1730;
  wire [1:0] n1731;
  wire [15:0] n1734;
  wire n1736;
  wire [1:0] n1737;
  wire [1:0] n1739;
  wire [1:0] n1742;
  wire [1:0] n1744;
  wire [1:0] n1746;
  wire [1:0] n1748;
  wire n1753;
  wire [1:0] n1754;
  wire [1:0] n1756;
  wire n1760;
  wire [1:0] n1761;
  wire [1:0] n1763;
  wire [6:0] n1767;
  wire [1:0] n1768;
  wire [7:0] n1771;
  wire [8:0] n1773;
  wire [1:0] n1774;
  wire [1:0] n1776;
  wire [11:0] n1779;
  wire [12:0] n1781;
  wire [1:0] n1782;
  wire [1:0] n1784;
  wire [15:0] n1787;
  wire n1789;
  wire [3:0] n1790;
  reg [15:0] n1791;
  reg [63:0] n1792;
  wire [15:0] n1793;
  wire n1796;
  wire [31:0] n1802;
  wire n1867;
  wire [2:0] n1871;
  wire [30:0] n1872;
  wire n1874;
  wire n1877;
  wire [2:0] n1879;
  wire [30:0] n1880;
  wire n1882;
  wire n1884;
  wire [2:0] n1885;
  wire [30:0] n1886;
  wire n1888;
  wire n1890;
  wire [2:0] n1891;
  wire [30:0] n1892;
  wire n1894;
  wire n1896;
  wire [5:0] n1899;
  wire n1901;
  wire n1902;
  wire n1903;
  wire n1904;
  wire n1905;
  wire n1906;
  wire n1907;
  wire n1908;
  wire n1909;
  wire n1910;
  wire n1912;
  wire n1913;
  wire n1914;
  wire n1915;
  wire n1916;
  wire n1917;
  wire n1918;
  wire n1919;
  wire n1920;
  wire n1921;
  wire n1923;
  wire n1924;
  wire n1925;
  wire n1926;
  wire n1927;
  wire n1928;
  wire n1929;
  wire n1930;
  wire n1931;
  wire n1932;
  wire n1934;
  wire n1935;
  wire n1936;
  wire n1937;
  wire n1938;
  wire n1939;
  wire n1940;
  wire n1941;
  wire n1942;
  wire n1943;
  wire n1945;
  wire n1946;
  wire n1947;
  wire n1948;
  wire n1949;
  wire n1950;
  wire n1951;
  wire n1952;
  wire n1953;
  wire n1954;
  wire n1956;
  wire n1957;
  wire n1958;
  wire n1959;
  wire n1960;
  wire n1961;
  wire n1962;
  wire n1963;
  wire n1964;
  wire n1965;
  wire n1967;
  wire n1968;
  wire n1969;
  wire n1970;
  wire n1971;
  wire n1972;
  wire n1973;
  wire n1974;
  wire n1975;
  wire n1976;
  wire n1978;
  wire n1979;
  wire n1980;
  wire n1981;
  wire n1982;
  wire n1983;
  wire n1984;
  wire n1985;
  wire n1986;
  wire n1987;
  wire [23:0] n1988;
  wire [23:0] n1989;
  wire [3:0] n1990;
  wire [127:0] n1991;
  wire [127:0] n1992;
  wire [127:0] n1993;
  wire [127:0] n1994;
  wire [31:0] n1995;
  wire [31:0] n1996;
  wire [127:0] n1997;
  wire [11:0] n1998;
  wire [11:0] n1999;
  wire [23:0] n2000;
  wire [3:0] n2001;
  wire [7:0] n2002;
  wire [7:0] n2003;
  wire [7:0] n2004;
  wire n2005;
  wire n2006;
  wire [15:0] n2007;
  reg [15:0] n2008;
  wire [15:0] n2009;
  reg [15:0] n2010;
  reg [31:0] n2011;
  reg [31:0] n2012;
  reg [31:0] n2013;
  reg [31:0] n2014;
  reg [31:0] n2015;
  reg [31:0] n2016;
  reg [1:0] n2017;
  reg [47:0] n2018;
  reg [7:0] n2019;
  wire [583:0] n2020;
  reg [583:0] n2021;
  wire [3:0] n2022;
  reg [3:0] n2023;
  wire n2024;
  wire n2025;
  wire [23:0] n2026;
  reg [23:0] n2027;
  wire n2028;
  wire n2029;
  wire [63:0] n2030;
  reg [63:0] n2031;
  wire n2032;
  wire n2033;
  wire [63:0] n2034;
  reg [63:0] n2035;
  wire [15:0] n2036;
  reg [15:0] n2037;
  wire [15:0] n2038;
  reg [15:0] n2039;
  reg n2040;
  reg n2041;
  wire n2042;
  wire [39:0] n2043;
  reg [39:0] n2044;
  wire [15:0] n2045;
  wire n2046;
  wire n2047;
  wire n2048;
  wire n2049;
  wire n2050;
  wire n2051;
  wire n2052;
  wire n2053;
  wire n2054;
  wire n2055;
  wire n2056;
  wire n2057;
  wire n2058;
  wire n2059;
  wire n2060;
  wire n2061;
  wire [3:0] n2062;
  wire n2063;
  wire n2064;
  wire n2065;
  wire n2066;
  wire n2067;
  wire n2068;
  wire n2069;
  wire n2070;
  wire n2071;
  wire n2072;
  wire n2073;
  wire n2074;
  wire n2075;
  wire n2076;
  wire n2077;
  wire n2078;
  wire [3:0] n2079;
  wire n2080;
  wire n2081;
  wire n2082;
  wire n2083;
  wire n2084;
  wire n2085;
  wire n2086;
  wire n2087;
  wire n2088;
  wire n2089;
  wire n2090;
  wire n2091;
  wire n2092;
  wire n2093;
  wire n2094;
  wire n2095;
  wire [3:0] n2096;
  wire n2097;
  wire n2098;
  wire n2099;
  wire n2100;
  wire n2101;
  wire n2102;
  wire n2103;
  wire n2104;
  wire n2105;
  wire n2106;
  wire n2107;
  wire n2108;
  wire n2109;
  wire n2110;
  wire n2111;
  wire n2112;
  wire [3:0] n2113;
  wire n2114;
  wire n2115;
  wire n2116;
  wire n2117;
  wire n2118;
  wire n2119;
  wire n2120;
  wire n2121;
  wire [5:0] n2122;
  wire [5:0] n2123;
  wire [5:0] n2124;
  wire [5:0] n2125;
  wire [5:0] n2126;
  wire [5:0] n2127;
  wire [5:0] n2128;
  wire [5:0] n2129;
  wire [23:0] n2130;
  wire n2131;
  wire n2132;
  wire n2133;
  wire n2134;
  wire n2135;
  wire n2136;
  wire n2137;
  wire n2138;
  wire [4:0] n2139;
  wire [4:0] n2140;
  wire [140:0] n2141;
  wire [4:0] n2142;
  wire [4:0] n2143;
  wire [140:0] n2144;
  wire [4:0] n2145;
  wire [4:0] n2146;
  wire [140:0] n2147;
  wire [4:0] n2148;
  wire [4:0] n2149;
  wire [140:0] n2150;
  wire [583:0] n2151;
  wire n2152;
  wire n2153;
  wire n2154;
  wire n2155;
  wire n2156;
  wire n2157;
  wire n2158;
  wire n2159;
  wire [4:0] n2160;
  wire [4:0] n2161;
  wire [4:0] n2162;
  wire [140:0] n2163;
  wire [4:0] n2164;
  wire [4:0] n2165;
  wire [140:0] n2166;
  wire [4:0] n2167;
  wire [4:0] n2168;
  wire [140:0] n2169;
  wire [4:0] n2170;
  wire [4:0] n2171;
  wire [135:0] n2172;
  wire [583:0] n2173;
  wire n2174;
  wire n2175;
  wire n2176;
  wire n2177;
  wire n2178;
  wire n2179;
  wire n2180;
  wire n2181;
  wire [24:0] n2182;
  wire [5:0] n2183;
  wire [5:0] n2184;
  wire [139:0] n2185;
  wire [5:0] n2186;
  wire [5:0] n2187;
  wire [139:0] n2188;
  wire [5:0] n2189;
  wire [5:0] n2190;
  wire [139:0] n2191;
  wire [5:0] n2192;
  wire [5:0] n2193;
  wire [114:0] n2194;
  wire [583:0] n2195;
  wire n2196;
  wire n2197;
  wire n2198;
  wire n2199;
  wire n2200;
  wire n2201;
  wire n2202;
  wire n2203;
  wire [9:0] n2204;
  wire [4:0] n2205;
  wire [4:0] n2206;
  wire [140:0] n2207;
  wire [4:0] n2208;
  wire [4:0] n2209;
  wire [140:0] n2210;
  wire [4:0] n2211;
  wire [4:0] n2212;
  wire [140:0] n2213;
  wire [4:0] n2214;
  wire [4:0] n2215;
  wire [130:0] n2216;
  wire [583:0] n2217;
  wire n2218;
  wire n2219;
  wire n2220;
  wire n2221;
  wire n2222;
  wire n2223;
  wire n2224;
  wire n2225;
  wire [30:0] n2226;
  wire [2:0] n2227;
  wire [2:0] n2228;
  wire [142:0] n2229;
  wire [2:0] n2230;
  wire [2:0] n2231;
  wire [142:0] n2232;
  wire [2:0] n2233;
  wire [2:0] n2234;
  wire [142:0] n2235;
  wire [2:0] n2236;
  wire [2:0] n2237;
  wire [111:0] n2238;
  wire [583:0] n2239;
  wire n2240;
  wire n2241;
  wire n2242;
  wire n2243;
  wire n2244;
  wire n2245;
  wire n2246;
  wire n2247;
  wire [14:0] n2248;
  wire [4:0] n2249;
  wire [4:0] n2250;
  wire [140:0] n2251;
  wire [4:0] n2252;
  wire [4:0] n2253;
  wire [140:0] n2254;
  wire [4:0] n2255;
  wire [4:0] n2256;
  wire [140:0] n2257;
  wire [4:0] n2258;
  wire [4:0] n2259;
  wire [125:0] n2260;
  wire [583:0] n2261;
  wire n2262;
  wire n2263;
  wire n2264;
  wire n2265;
  wire n2266;
  wire n2267;
  wire n2268;
  wire n2269;
  wire [33:0] n2270;
  wire [1:0] n2271;
  wire [1:0] n2272;
  wire [143:0] n2273;
  wire [1:0] n2274;
  wire [1:0] n2275;
  wire [143:0] n2276;
  wire [1:0] n2277;
  wire [1:0] n2278;
  wire [143:0] n2279;
  wire [1:0] n2280;
  wire [1:0] n2281;
  wire [109:0] n2282;
  wire [583:0] n2283;
  wire n2284;
  wire n2285;
  wire n2286;
  wire n2287;
  wire n2288;
  wire n2289;
  wire n2290;
  wire n2291;
  wire [35:0] n2292;
  wire n2293;
  wire n2294;
  wire [144:0] n2295;
  wire n2296;
  wire n2297;
  wire [144:0] n2298;
  wire n2299;
  wire n2300;
  wire [144:0] n2301;
  wire n2302;
  wire n2303;
  wire [108:0] n2304;
  wire [583:0] n2305;
  wire n2306;
  wire n2307;
  wire n2308;
  wire n2309;
  wire n2310;
  wire n2311;
  wire n2312;
  wire n2313;
  wire [36:0] n2314;
  wire n2315;
  wire n2316;
  wire [144:0] n2317;
  wire n2318;
  wire n2319;
  wire [144:0] n2320;
  wire n2321;
  wire n2322;
  wire [144:0] n2323;
  wire n2324;
  wire n2325;
  wire [107:0] n2326;
  wire [583:0] n2327;
  wire n2328;
  wire n2329;
  wire n2330;
  wire n2331;
  wire n2332;
  wire n2333;
  wire n2334;
  wire n2335;
  wire [37:0] n2336;
  wire n2337;
  wire n2338;
  wire [144:0] n2339;
  wire n2340;
  wire n2341;
  wire [144:0] n2342;
  wire n2343;
  wire n2344;
  wire [144:0] n2345;
  wire n2346;
  wire n2347;
  wire [106:0] n2348;
  wire [583:0] n2349;
  wire n2350;
  wire n2351;
  wire n2352;
  wire n2353;
  wire n2354;
  wire n2355;
  wire n2356;
  wire n2357;
  wire [38:0] n2358;
  wire n2359;
  wire n2360;
  wire [144:0] n2361;
  wire n2362;
  wire n2363;
  wire [144:0] n2364;
  wire n2365;
  wire n2366;
  wire [144:0] n2367;
  wire n2368;
  wire n2369;
  wire [105:0] n2370;
  wire [583:0] n2371;
  wire n2372;
  wire n2373;
  wire n2374;
  wire n2375;
  wire n2376;
  wire n2377;
  wire n2378;
  wire n2379;
  wire [19:0] n2380;
  wire [4:0] n2381;
  wire [4:0] n2382;
  wire [140:0] n2383;
  wire [4:0] n2384;
  wire [4:0] n2385;
  wire [140:0] n2386;
  wire [4:0] n2387;
  wire [4:0] n2388;
  wire [140:0] n2389;
  wire [4:0] n2390;
  wire [4:0] n2391;
  wire [120:0] n2392;
  wire [583:0] n2393;
  wire n2394;
  wire n2395;
  wire n2396;
  wire n2397;
  wire n2398;
  wire n2399;
  wire n2400;
  wire n2401;
  wire [45:0] n2402;
  wire [5:0] n2403;
  wire [5:0] n2404;
  wire [139:0] n2405;
  wire [5:0] n2406;
  wire [5:0] n2407;
  wire [139:0] n2408;
  wire [5:0] n2409;
  wire [5:0] n2410;
  wire [139:0] n2411;
  wire [5:0] n2412;
  wire [5:0] n2413;
  wire [93:0] n2414;
  wire [583:0] n2415;
  wire n2416;
  wire n2417;
  wire n2418;
  wire n2419;
  wire n2420;
  wire n2421;
  wire n2422;
  wire n2423;
  wire [39:0] n2424;
  wire [5:0] n2425;
  wire [5:0] n2426;
  wire [139:0] n2427;
  wire [5:0] n2428;
  wire [5:0] n2429;
  wire [139:0] n2430;
  wire [5:0] n2431;
  wire [5:0] n2432;
  wire [139:0] n2433;
  wire [5:0] n2434;
  wire [5:0] n2435;
  wire [99:0] n2436;
  wire [583:0] n2437;
  wire n2438;
  wire n2439;
  wire n2440;
  wire n2441;
  wire n2442;
  wire n2443;
  wire n2444;
  wire n2445;
  wire [51:0] n2446;
  wire [5:0] n2447;
  wire [5:0] n2448;
  wire [139:0] n2449;
  wire [5:0] n2450;
  wire [5:0] n2451;
  wire [139:0] n2452;
  wire [5:0] n2453;
  wire [5:0] n2454;
  wire [139:0] n2455;
  wire [5:0] n2456;
  wire [5:0] n2457;
  wire [87:0] n2458;
  wire [583:0] n2459;
  wire n2460;
  wire n2461;
  wire n2462;
  wire n2463;
  wire n2464;
  wire n2465;
  wire n2466;
  wire n2467;
  wire [57:0] n2468;
  wire [5:0] n2469;
  wire [5:0] n2470;
  wire [139:0] n2471;
  wire [5:0] n2472;
  wire [5:0] n2473;
  wire [139:0] n2474;
  wire [5:0] n2475;
  wire [5:0] n2476;
  wire [139:0] n2477;
  wire [5:0] n2478;
  wire [5:0] n2479;
  wire [81:0] n2480;
  wire [583:0] n2481;
  wire n2482;
  wire n2483;
  wire n2484;
  wire n2485;
  wire n2486;
  wire n2487;
  wire n2488;
  wire n2489;
  wire [63:0] n2490;
  wire [15:0] n2491;
  wire [15:0] n2492;
  wire [129:0] n2493;
  wire [15:0] n2494;
  wire [15:0] n2495;
  wire [129:0] n2496;
  wire [15:0] n2497;
  wire [15:0] n2498;
  wire [129:0] n2499;
  wire [15:0] n2500;
  wire [15:0] n2501;
  wire [65:0] n2502;
  wire [583:0] n2503;
  wire n2504;
  wire n2505;
  wire n2506;
  wire n2507;
  wire n2508;
  wire n2509;
  wire n2510;
  wire n2511;
  wire [79:0] n2512;
  wire [15:0] n2513;
  wire [15:0] n2514;
  wire [129:0] n2515;
  wire [15:0] n2516;
  wire [15:0] n2517;
  wire [129:0] n2518;
  wire [15:0] n2519;
  wire [15:0] n2520;
  wire [129:0] n2521;
  wire [15:0] n2522;
  wire [15:0] n2523;
  wire [49:0] n2524;
  wire [583:0] n2525;
  wire n2526;
  wire n2527;
  wire n2528;
  wire n2529;
  wire n2530;
  wire n2531;
  wire n2532;
  wire n2533;
  wire [15:0] n2534;
  wire [15:0] n2535;
  wire [15:0] n2536;
  wire [15:0] n2537;
  wire [15:0] n2538;
  wire [15:0] n2539;
  wire [15:0] n2540;
  wire [15:0] n2541;
  wire [63:0] n2542;
  wire n2543;
  wire n2544;
  wire n2545;
  wire n2546;
  wire n2547;
  wire n2548;
  wire n2549;
  wire n2550;
  wire [95:0] n2551;
  wire [15:0] n2552;
  wire [15:0] n2553;
  wire [129:0] n2554;
  wire [15:0] n2555;
  wire [15:0] n2556;
  wire [129:0] n2557;
  wire [15:0] n2558;
  wire [15:0] n2559;
  wire [129:0] n2560;
  wire [15:0] n2561;
  wire [15:0] n2562;
  wire [33:0] n2563;
  wire [583:0] n2564;
  wire n2565;
  wire n2566;
  wire n2567;
  wire n2568;
  wire n2569;
  wire n2570;
  wire n2571;
  wire n2572;
  wire [111:0] n2573;
  wire [15:0] n2574;
  wire [15:0] n2575;
  wire [129:0] n2576;
  wire [15:0] n2577;
  wire [15:0] n2578;
  wire [129:0] n2579;
  wire [15:0] n2580;
  wire [15:0] n2581;
  wire [129:0] n2582;
  wire [15:0] n2583;
  wire [15:0] n2584;
  wire [17:0] n2585;
  wire [583:0] n2586;
  wire n2587;
  wire n2588;
  wire n2589;
  wire n2590;
  wire n2591;
  wire n2592;
  wire n2593;
  wire n2594;
  wire [127:0] n2595;
  wire n2596;
  wire n2597;
  wire [144:0] n2598;
  wire n2599;
  wire n2600;
  wire [144:0] n2601;
  wire n2602;
  wire n2603;
  wire [144:0] n2604;
  wire n2605;
  wire n2606;
  wire [16:0] n2607;
  wire [583:0] n2608;
  wire n2609;
  wire n2610;
  wire n2611;
  wire n2612;
  wire n2613;
  wire n2614;
  wire n2615;
  wire n2616;
  wire [128:0] n2617;
  wire n2618;
  wire n2619;
  wire [144:0] n2620;
  wire n2621;
  wire n2622;
  wire [144:0] n2623;
  wire n2624;
  wire n2625;
  wire [144:0] n2626;
  wire n2627;
  wire n2628;
  wire [15:0] n2629;
  wire [583:0] n2630;
  wire n2631;
  wire n2632;
  wire n2633;
  wire n2634;
  wire n2635;
  wire n2636;
  wire n2637;
  wire n2638;
  wire [129:0] n2639;
  wire n2640;
  wire n2641;
  wire [144:0] n2642;
  wire n2643;
  wire n2644;
  wire [144:0] n2645;
  wire n2646;
  wire n2647;
  wire [144:0] n2648;
  wire n2649;
  wire n2650;
  wire [14:0] n2651;
  wire [583:0] n2652;
  wire n2653;
  wire n2654;
  wire n2655;
  wire n2656;
  wire n2657;
  wire n2658;
  wire n2659;
  wire n2660;
  wire [130:0] n2661;
  wire n2662;
  wire n2663;
  wire [144:0] n2664;
  wire n2665;
  wire n2666;
  wire [144:0] n2667;
  wire n2668;
  wire n2669;
  wire [144:0] n2670;
  wire n2671;
  wire n2672;
  wire [13:0] n2673;
  wire [583:0] n2674;
  wire n2675;
  wire n2676;
  wire n2677;
  wire n2678;
  wire n2679;
  wire n2680;
  wire n2681;
  wire n2682;
  wire [131:0] n2683;
  wire n2684;
  wire n2685;
  wire [144:0] n2686;
  wire n2687;
  wire n2688;
  wire [144:0] n2689;
  wire n2690;
  wire n2691;
  wire [144:0] n2692;
  wire n2693;
  wire n2694;
  wire [12:0] n2695;
  wire [583:0] n2696;
  wire n2697;
  wire n2698;
  wire n2699;
  wire n2700;
  wire n2701;
  wire n2702;
  wire n2703;
  wire n2704;
  wire [132:0] n2705;
  wire n2706;
  wire n2707;
  wire [144:0] n2708;
  wire n2709;
  wire n2710;
  wire [144:0] n2711;
  wire n2712;
  wire n2713;
  wire [144:0] n2714;
  wire n2715;
  wire n2716;
  wire [11:0] n2717;
  wire [583:0] n2718;
  wire n2719;
  wire n2720;
  wire n2721;
  wire n2722;
  wire n2723;
  wire n2724;
  wire n2725;
  wire n2726;
  wire [133:0] n2727;
  wire [2:0] n2728;
  wire [2:0] n2729;
  wire [142:0] n2730;
  wire [2:0] n2731;
  wire [2:0] n2732;
  wire [142:0] n2733;
  wire [2:0] n2734;
  wire [2:0] n2735;
  wire [142:0] n2736;
  wire [2:0] n2737;
  wire [2:0] n2738;
  wire [8:0] n2739;
  wire [583:0] n2740;
  wire n2741;
  wire n2742;
  wire n2743;
  wire n2744;
  wire n2745;
  wire n2746;
  wire n2747;
  wire n2748;
  wire [137:0] n2749;
  wire [3:0] n2750;
  wire [3:0] n2751;
  wire [141:0] n2752;
  wire [3:0] n2753;
  wire [3:0] n2754;
  wire [141:0] n2755;
  wire [3:0] n2756;
  wire [3:0] n2757;
  wire [141:0] n2758;
  wire [3:0] n2759;
  wire [3:0] n2760;
  wire [3:0] n2761;
  wire [583:0] n2762;
  wire n2763;
  wire n2764;
  wire n2765;
  wire n2766;
  wire n2767;
  wire n2768;
  wire n2769;
  wire n2770;
  wire [141:0] n2771;
  wire [3:0] n2772;
  wire [3:0] n2773;
  wire [141:0] n2774;
  wire [3:0] n2775;
  wire [3:0] n2776;
  wire [141:0] n2777;
  wire [3:0] n2778;
  wire [3:0] n2779;
  wire [141:0] n2780;
  wire [3:0] n2781;
  wire [3:0] n2782;
  wire [583:0] n2783;
  wire n2784;
  wire n2785;
  wire n2786;
  wire n2787;
  wire n2788;
  wire n2789;
  wire n2790;
  wire n2791;
  wire [136:0] n2792;
  wire n2793;
  wire n2794;
  wire [144:0] n2795;
  wire n2796;
  wire n2797;
  wire [144:0] n2798;
  wire n2799;
  wire n2800;
  wire [144:0] n2801;
  wire n2802;
  wire n2803;
  wire [7:0] n2804;
  wire [583:0] n2805;
  wire [15:0] n2806;
  wire [5:0] n2807;
  wire n2808;
  wire [31:0] n2809;
  wire [15:0] n2810;
  wire [111:0] n2811;
  wire [127:0] n2813;
  wire [31:0] n2814;
  wire [15:0] n2815;
  wire n2816;
  wire n2817;
  wire n2818;
  wire n2819;
  wire n2820;
  wire n2821;
  wire n2822;
  wire n2823;
  wire [15:0] n2824;
  wire [15:0] n2825;
  wire [15:0] n2826;
  wire [15:0] n2827;
  wire [15:0] n2828;
  wire [15:0] n2829;
  wire [15:0] n2830;
  wire [15:0] n2831;
  wire [63:0] n2832;
  wire [15:0] n2833;
  wire [5:0] n2834;
  wire n2835;
  wire [2:0] n2836;
  wire [2:0] n2837;
  assign uo_out = n2002; //(module output)
  assign uio_out = n2003; //(module output)
  assign uio_oe = n2004; //(module output)
  /*# pemu_top.vhdl:58:18 */
  assign rdat = reg_dat; // (signal)
  /*# pemu_top.vhdl:61:12 */
  assign reg_dat = n2008; // (signal)
  /*# pemu_top.vhdl:62:12 */
  assign scratch = n2010; // (signal)
  /*# pemu_top.vhdl:64:12 */
  assign prog_sel = n26; // (signal)
  /*# pemu_top.vhdl:65:12 */
  assign pc_arr = n1988; // (signal)
  /*# pemu_top.vhdl:67:12 */
  assign prog_raddr = n1989; // (signal)
  /*# pemu_top.vhdl:68:12 */
  assign pair_v = n1990; // (signal)
  /*# pemu_top.vhdl:70:12 */
  assign pin_out = n2011; // (signal)
  /*# pemu_top.vhdl:70:21 */
  assign pin_dir = n2012; // (signal)
  /*# pemu_top.vhdl:70:30 */
  assign pin_od = n2013; // (signal)
  /*# pemu_top.vhdl:71:12 */
  assign pad = n95; // (signal)
  /*# pemu_top.vhdl:71:17 */
  assign s1 = n2014; // (signal)
  /*# pemu_top.vhdl:71:21 */
  assign s2 = n2015; // (signal)
  /*# pemu_top.vhdl:71:25 */
  assign s3 = n2016; // (signal)
  /*# pemu_top.vhdl:72:12 */
  assign rst_q = n2017; // (signal)
  /*# pemu_top.vhdl:73:12 */
  assign rst = n13; // (signal)
  /*# pemu_top.vhdl:74:12 */
  assign tb = n2018; // (signal)
  /*# pemu_top.vhdl:75:12 */
  assign tb24 = n100; // (signal)
  /*# pemu_top.vhdl:76:12 */
  assign irq = n2019; // (signal)
  /*# pemu_top.vhdl:78:12 */
  assign cfg = n2021; // (signal)
  /*# pemu_top.vhdl:79:12 */
  assign enable = n2023; // (signal)
  /*# pemu_top.vhdl:79:20 */
  assign restart = n366; // (signal)
  /*# pemu_top.vhdl:81:12 */
  assign start_pc = n2027; // (signal)
  /*# pemu_top.vhdl:82:12 */
  assign om = n1991; // (signal)
  /*# pemu_top.vhdl:82:16 */
  assign ov = n1992; // (signal)
  /*# pemu_top.vhdl:82:20 */
  assign dm = n1993; // (signal)
  /*# pemu_top.vhdl:82:24 */
  assign dv = n1994; // (signal)
  /*# pemu_top.vhdl:84:12 */
  assign iset = n1995; // (signal)
  /*# pemu_top.vhdl:84:18 */
  assign iclr = n1996; // (signal)
  /*# pemu_top.vhdl:85:12 */
  assign tx_push = n369; // (signal)
  /*# pemu_top.vhdl:85:21 */
  assign rx_pop = n372; // (signal)
  /*# pemu_top.vhdl:86:12 */
  assign tx_lo = n2031; // (signal)
  /*# pemu_top.vhdl:87:12 */
  assign tx_word = n295; // (signal)
  /*# pemu_top.vhdl:88:12 */
  assign rx_data = n1997; // (signal)
  /*# pemu_top.vhdl:90:12 */
  assign tx_lvl = n1998; // (signal)
  /*# pemu_top.vhdl:90:20 */
  assign rx_lvl = n1999; // (signal)
  /*# pemu_top.vhdl:91:12 */
  assign pc_dbg = n2000; // (signal)
  /*# pemu_top.vhdl:92:12 */
  assign f_dbg = n2001; // (signal)
  /*# pemu_top.vhdl:93:12 */
  assign rx_hold = n2035; // (signal)
  /*# pemu_top.vhdl:96:12 */
  assign code = n2037; // (signal)
  /*# pemu_top.vhdl:96:18 */
  assign hits = n2039; // (signal)
  /*# pemu_top.vhdl:97:12 */
  assign armed = n2040; // (signal)
  /*# pemu_top.vhdl:97:19 */
  assign ev = n2041; // (signal)
  /*# pemu_top.vhdl:99:12 */
  assign grp = n2044; // (signal)
  /*# pemu_top.vhdl:124:18 */
  assign n4 = ~rst_n;
  /*# pemu_top.vhdl:127:27 */
  assign n6 = rst_q[0]; // extract
  /*# pemu_top.vhdl:127:31 */
  assign n8 = {n6, 1'b1};
  /*# pemu_top.vhdl:130:17 */
  assign n13 = rst_q[1]; // extract
  /*# pemu_top.vhdl:132:5 */
  host_spi_Brtl u_host (
    .clk(clk),
    .rst_n(rst),
    .sck(n14),
    .mosi(n15),
    .cs_n(n16),
    .bus_rdat(rdat),
    .miso(miso),
    .bus_addr(addr),
    .bus_wdat(wdat),
    .bus_we(we),
    .bus_re(re));
  /*# pemu_top.vhdl:135:25 */
  assign n14 = ui_in[0]; // extract
  /*# pemu_top.vhdl:135:43 */
  assign n15 = ui_in[1]; // extract
  /*# pemu_top.vhdl:135:61 */
  assign n16 = ui_in[2]; // extract
  /*# pemu_top.vhdl:140:30 */
  assign n23 = addr[15:8]; // extract
  /*# pemu_top.vhdl:140:44 */
  assign n25 = n23 == 8'b00000000;
  /*# pemu_top.vhdl:140:21 */
  assign n26 = n25 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:144:30 */
  assign n28 = addr[5:0]; // extract
  /*# pemu_top.vhdl:144:63 */
  assign n29 = enable[0]; // extract
  /*# pemu_top.vhdl:144:67 */
  assign n30 = ~n29;
  /*# pemu_top.vhdl:144:73 */
  assign n31 = re & n30;
  /*# pemu_top.vhdl:145:26 */
  assign n32 = prog_sel & n31;
  /*# pemu_top.vhdl:145:64 */
  assign n33 = addr[7:6]; // extract
  /*# pemu_top.vhdl:145:49 */
  assign n34 = {29'b0, n33};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n35 = {1'b0, n34};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n37 = n35 == 32'b00000000000000000000000000000000;
  /*# pemu_top.vhdl:145:45 */
  assign n38 = n37 & n32;
  /*# pemu_top.vhdl:144:52 */
  assign n39 = n38 ? n28 : n40;
  /*# pemu_top.vhdl:146:37 */
  assign n40 = pc_arr[23:18]; // extract
  /*# pemu_top.vhdl:147:29 */
  assign n41 = cfg[477]; // extract
  /*# pemu_top.vhdl:144:30 */
  assign n42 = addr[5:0]; // extract
  /*# pemu_top.vhdl:144:63 */
  assign n43 = enable[1]; // extract
  /*# pemu_top.vhdl:144:67 */
  assign n44 = ~n43;
  /*# pemu_top.vhdl:144:73 */
  assign n45 = re & n44;
  /*# pemu_top.vhdl:145:26 */
  assign n46 = prog_sel & n45;
  /*# pemu_top.vhdl:145:64 */
  assign n47 = addr[7:6]; // extract
  /*# pemu_top.vhdl:145:49 */
  assign n48 = {29'b0, n47};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n49 = {1'b0, n48};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n51 = n49 == 32'b00000000000000000000000000000001;
  /*# pemu_top.vhdl:145:45 */
  assign n52 = n51 & n46;
  /*# pemu_top.vhdl:144:52 */
  assign n53 = n52 ? n42 : n54;
  /*# pemu_top.vhdl:146:37 */
  assign n54 = pc_arr[17:12]; // extract
  /*# pemu_top.vhdl:147:29 */
  assign n55 = cfg[331]; // extract
  /*# pemu_top.vhdl:144:30 */
  assign n56 = addr[5:0]; // extract
  /*# pemu_top.vhdl:144:63 */
  assign n57 = enable[2]; // extract
  /*# pemu_top.vhdl:144:67 */
  assign n58 = ~n57;
  /*# pemu_top.vhdl:144:73 */
  assign n59 = re & n58;
  /*# pemu_top.vhdl:145:26 */
  assign n60 = prog_sel & n59;
  /*# pemu_top.vhdl:145:64 */
  assign n61 = addr[7:6]; // extract
  /*# pemu_top.vhdl:145:49 */
  assign n62 = {29'b0, n61};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n63 = {1'b0, n62};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n65 = n63 == 32'b00000000000000000000000000000010;
  /*# pemu_top.vhdl:145:45 */
  assign n66 = n65 & n60;
  /*# pemu_top.vhdl:144:52 */
  assign n67 = n66 ? n56 : n68;
  /*# pemu_top.vhdl:146:37 */
  assign n68 = pc_arr[11:6]; // extract
  /*# pemu_top.vhdl:147:29 */
  assign n69 = cfg[185]; // extract
  /*# pemu_top.vhdl:144:30 */
  assign n70 = addr[5:0]; // extract
  /*# pemu_top.vhdl:144:63 */
  assign n71 = enable[3]; // extract
  /*# pemu_top.vhdl:144:67 */
  assign n72 = ~n71;
  /*# pemu_top.vhdl:144:73 */
  assign n73 = re & n72;
  /*# pemu_top.vhdl:145:26 */
  assign n74 = prog_sel & n73;
  /*# pemu_top.vhdl:145:64 */
  assign n75 = addr[7:6]; // extract
  /*# pemu_top.vhdl:145:49 */
  assign n76 = {29'b0, n75};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n77 = {1'b0, n76};  // uext
  /*# pemu_top.vhdl:145:78 */
  assign n79 = n77 == 32'b00000000000000000000000000000011;
  /*# pemu_top.vhdl:145:45 */
  assign n80 = n79 & n74;
  /*# pemu_top.vhdl:144:52 */
  assign n81 = n80 ? n70 : n82;
  /*# pemu_top.vhdl:146:37 */
  assign n82 = pc_arr[5:0]; // extract
  /*# pemu_top.vhdl:147:29 */
  assign n83 = cfg[39]; // extract
  /*# pemu_top.vhdl:150:5 */
  prog_mem_Brtl u_prog (
    .clk(clk),
    .rst_n(rst),
    .we(n84),
    .waddr(n85),
    .wdata(wdat),
    .pair(pair_v),
    .raddr(prog_raddr),
    .rdata(instr_arr));
  /*# pemu_top.vhdl:152:48 */
  assign n84 = we & prog_sel;
  /*# pemu_top.vhdl:152:75 */
  assign n85 = addr[7:0]; // extract
  /*# pemu_top.vhdl:161:42 */
  assign n89 = ui_in[7:4]; // extract
  /*# pemu_top.vhdl:162:35 */
  assign n92 = pin_out[9:4]; // extract
  /*# pemu_top.vhdl:158:18 */
  assign n94 = n90[31:18]; // extract
  /*# pemu_top.vhdl:158:18 */
  assign n95 = {n94, uio_in, n92, n89};
  /*# pemu_top.vhdl:167:15 */
  assign n98 = tb[23:0]; // extract
  /*# pemu_top.vhdl:167:29 */
  assign n100 = {n98, 8'b00000000};
  /*# pemu_top.vhdl:170:9 */
  engine_Brtl \eng_g[0]_u_eng  (
    .clk(clk),
    .rst_n(rst),
    .\cfg[in_base] (n102),
    .\cfg[out_base] (n103),
    .\cfg[set_base] (n104),
    .\cfg[side_base] (n105),
    .\cfg[jmp_pin] (n106),
    .\cfg[out_count] (n107),
    .\cfg[set_count] (n108),
    .\cfg[side_n] (n109),
    .\cfg[side_opt] (n110),
    .\cfg[in_right] (n111),
    .\cfg[out_right] (n112),
    .\cfg[pair] (n113),
    .\cfg[wrap_top] (n114),
    .\cfg[wrap_bottom] (n115),
    .\cfg[push_thresh] (n116),
    .\cfg[pull_thresh] (n117),
    .\cfg[nco_inc] (n118),
    .\cfg[lc_poly] (n119),
    .\cfg[lc_msb] (n120),
    .\cfg[lc_out] (n121),
    .\cfg[lc_in] (n122),
    .\cfg[lc_nrzi] (n123),
    .\cfg[lc_diff] (n124),
    .\cfg[lc_ones] (n125),
    .\cfg[lc_stuff] (n126),
    .\cfg[pll_on] (n127),
    .\cfg[pll_p] (n128),
    .\cfg[pll_i] (n129),
    .enable(n130),
    .restart(n131),
    .start_pc(n132),
    .instr(n134),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n141),
    .tx_data(tx_word),
    .rx_pop(n143),
    .pc_out(\eng_g[0]_u_eng.pc_out ),
    .out_mask(\eng_g[0]_u_eng.out_mask ),
    .out_val(\eng_g[0]_u_eng.out_val ),
    .dir_mask(\eng_g[0]_u_eng.dir_mask ),
    .dir_val(\eng_g[0]_u_eng.dir_val ),
    .irq_set(\eng_g[0]_u_eng.irq_set ),
    .irq_clr(\eng_g[0]_u_eng.irq_clr ),
    .tx_level(\eng_g[0]_u_eng.tx_level ),
    .rx_data(\eng_g[0]_u_eng.rx_data ),
    .rx_level(\eng_g[0]_u_eng.rx_level ),
    .pc_dbg(\eng_g[0]_u_eng.pc_dbg ),
    .f_dbg(\eng_g[0]_u_eng.f_dbg ));
  /*# pemu_top.vhdl:170:9 */
  assign n102 = cfg[442:438]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n103 = cfg[447:443]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n104 = cfg[452:448]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n105 = cfg[457:453]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n106 = cfg[462:458]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n107 = cfg[468:463]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n108 = cfg[471:469]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n109 = cfg[473:472]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n110 = cfg[474]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n111 = cfg[475]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n112 = cfg[476]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n113 = cfg[477]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n114 = cfg[483:478]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n115 = cfg[489:484]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n116 = cfg[495:490]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n117 = cfg[501:496]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n118 = cfg[533:502]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n119 = cfg[565:534]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n120 = cfg[566]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n121 = cfg[567]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n122 = cfg[568]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n123 = cfg[569]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n124 = cfg[570]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n125 = cfg[571]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n126 = cfg[574:572]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n127 = cfg[575]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n128 = cfg[579:576]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n129 = cfg[583:580]; // extract
  /*# pemu_top.vhdl:173:33 */
  assign n130 = enable[0]; // extract
  /*# pemu_top.vhdl:173:56 */
  assign n131 = restart[0]; // extract
  /*# pemu_top.vhdl:173:81 */
  assign n132 = start_pc[23:18]; // extract
  /*# pemu_top.vhdl:174:56 */
  assign n134 = instr_arr[63:48]; // extract
  /*# pemu_top.vhdl:179:35 */
  assign n141 = tx_push[0]; // extract
  /*# pemu_top.vhdl:180:33 */
  assign n143 = rx_pop[0]; // extract
  /*# pemu_top.vhdl:170:9 */
  engine_Brtl \eng_g[1]_u_eng  (
    .clk(clk),
    .rst_n(rst),
    .\cfg[in_base] (n149),
    .\cfg[out_base] (n150),
    .\cfg[set_base] (n151),
    .\cfg[side_base] (n152),
    .\cfg[jmp_pin] (n153),
    .\cfg[out_count] (n154),
    .\cfg[set_count] (n155),
    .\cfg[side_n] (n156),
    .\cfg[side_opt] (n157),
    .\cfg[in_right] (n158),
    .\cfg[out_right] (n159),
    .\cfg[pair] (n160),
    .\cfg[wrap_top] (n161),
    .\cfg[wrap_bottom] (n162),
    .\cfg[push_thresh] (n163),
    .\cfg[pull_thresh] (n164),
    .\cfg[nco_inc] (n165),
    .\cfg[lc_poly] (n166),
    .\cfg[lc_msb] (n167),
    .\cfg[lc_out] (n168),
    .\cfg[lc_in] (n169),
    .\cfg[lc_nrzi] (n170),
    .\cfg[lc_diff] (n171),
    .\cfg[lc_ones] (n172),
    .\cfg[lc_stuff] (n173),
    .\cfg[pll_on] (n174),
    .\cfg[pll_p] (n175),
    .\cfg[pll_i] (n176),
    .enable(n177),
    .restart(n178),
    .start_pc(n179),
    .instr(n181),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n188),
    .tx_data(tx_word),
    .rx_pop(n190),
    .pc_out(\eng_g[1]_u_eng.pc_out ),
    .out_mask(\eng_g[1]_u_eng.out_mask ),
    .out_val(\eng_g[1]_u_eng.out_val ),
    .dir_mask(\eng_g[1]_u_eng.dir_mask ),
    .dir_val(\eng_g[1]_u_eng.dir_val ),
    .irq_set(\eng_g[1]_u_eng.irq_set ),
    .irq_clr(\eng_g[1]_u_eng.irq_clr ),
    .tx_level(\eng_g[1]_u_eng.tx_level ),
    .rx_data(\eng_g[1]_u_eng.rx_data ),
    .rx_level(\eng_g[1]_u_eng.rx_level ),
    .pc_dbg(\eng_g[1]_u_eng.pc_dbg ),
    .f_dbg(\eng_g[1]_u_eng.f_dbg ));
  /*# pemu_top.vhdl:170:9 */
  assign n149 = cfg[296:292]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n150 = cfg[301:297]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n151 = cfg[306:302]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n152 = cfg[311:307]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n153 = cfg[316:312]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n154 = cfg[322:317]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n155 = cfg[325:323]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n156 = cfg[327:326]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n157 = cfg[328]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n158 = cfg[329]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n159 = cfg[330]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n160 = cfg[331]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n161 = cfg[337:332]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n162 = cfg[343:338]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n163 = cfg[349:344]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n164 = cfg[355:350]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n165 = cfg[387:356]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n166 = cfg[419:388]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n167 = cfg[420]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n168 = cfg[421]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n169 = cfg[422]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n170 = cfg[423]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n171 = cfg[424]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n172 = cfg[425]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n173 = cfg[428:426]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n174 = cfg[429]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n175 = cfg[433:430]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n176 = cfg[437:434]; // extract
  /*# pemu_top.vhdl:173:33 */
  assign n177 = enable[1]; // extract
  /*# pemu_top.vhdl:173:56 */
  assign n178 = restart[1]; // extract
  /*# pemu_top.vhdl:173:81 */
  assign n179 = start_pc[17:12]; // extract
  /*# pemu_top.vhdl:174:56 */
  assign n181 = instr_arr[47:32]; // extract
  /*# pemu_top.vhdl:179:35 */
  assign n188 = tx_push[1]; // extract
  /*# pemu_top.vhdl:180:33 */
  assign n190 = rx_pop[1]; // extract
  /*# pemu_top.vhdl:170:9 */
  engine_Brtl \eng_g[2]_u_eng  (
    .clk(clk),
    .rst_n(rst),
    .\cfg[in_base] (n196),
    .\cfg[out_base] (n197),
    .\cfg[set_base] (n198),
    .\cfg[side_base] (n199),
    .\cfg[jmp_pin] (n200),
    .\cfg[out_count] (n201),
    .\cfg[set_count] (n202),
    .\cfg[side_n] (n203),
    .\cfg[side_opt] (n204),
    .\cfg[in_right] (n205),
    .\cfg[out_right] (n206),
    .\cfg[pair] (n207),
    .\cfg[wrap_top] (n208),
    .\cfg[wrap_bottom] (n209),
    .\cfg[push_thresh] (n210),
    .\cfg[pull_thresh] (n211),
    .\cfg[nco_inc] (n212),
    .\cfg[lc_poly] (n213),
    .\cfg[lc_msb] (n214),
    .\cfg[lc_out] (n215),
    .\cfg[lc_in] (n216),
    .\cfg[lc_nrzi] (n217),
    .\cfg[lc_diff] (n218),
    .\cfg[lc_ones] (n219),
    .\cfg[lc_stuff] (n220),
    .\cfg[pll_on] (n221),
    .\cfg[pll_p] (n222),
    .\cfg[pll_i] (n223),
    .enable(n224),
    .restart(n225),
    .start_pc(n226),
    .instr(n228),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n235),
    .tx_data(tx_word),
    .rx_pop(n237),
    .pc_out(\eng_g[2]_u_eng.pc_out ),
    .out_mask(\eng_g[2]_u_eng.out_mask ),
    .out_val(\eng_g[2]_u_eng.out_val ),
    .dir_mask(\eng_g[2]_u_eng.dir_mask ),
    .dir_val(\eng_g[2]_u_eng.dir_val ),
    .irq_set(\eng_g[2]_u_eng.irq_set ),
    .irq_clr(\eng_g[2]_u_eng.irq_clr ),
    .tx_level(\eng_g[2]_u_eng.tx_level ),
    .rx_data(\eng_g[2]_u_eng.rx_data ),
    .rx_level(\eng_g[2]_u_eng.rx_level ),
    .pc_dbg(\eng_g[2]_u_eng.pc_dbg ),
    .f_dbg(\eng_g[2]_u_eng.f_dbg ));
  /*# pemu_top.vhdl:170:9 */
  assign n196 = cfg[150:146]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n197 = cfg[155:151]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n198 = cfg[160:156]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n199 = cfg[165:161]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n200 = cfg[170:166]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n201 = cfg[176:171]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n202 = cfg[179:177]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n203 = cfg[181:180]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n204 = cfg[182]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n205 = cfg[183]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n206 = cfg[184]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n207 = cfg[185]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n208 = cfg[191:186]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n209 = cfg[197:192]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n210 = cfg[203:198]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n211 = cfg[209:204]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n212 = cfg[241:210]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n213 = cfg[273:242]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n214 = cfg[274]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n215 = cfg[275]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n216 = cfg[276]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n217 = cfg[277]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n218 = cfg[278]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n219 = cfg[279]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n220 = cfg[282:280]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n221 = cfg[283]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n222 = cfg[287:284]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n223 = cfg[291:288]; // extract
  /*# pemu_top.vhdl:173:33 */
  assign n224 = enable[2]; // extract
  /*# pemu_top.vhdl:173:56 */
  assign n225 = restart[2]; // extract
  /*# pemu_top.vhdl:173:81 */
  assign n226 = start_pc[11:6]; // extract
  /*# pemu_top.vhdl:174:56 */
  assign n228 = instr_arr[31:16]; // extract
  /*# pemu_top.vhdl:179:35 */
  assign n235 = tx_push[2]; // extract
  /*# pemu_top.vhdl:180:33 */
  assign n237 = rx_pop[2]; // extract
  /*# pemu_top.vhdl:170:9 */
  engine_Brtl \eng_g[3]_u_eng  (
    .clk(clk),
    .rst_n(rst),
    .\cfg[in_base] (n243),
    .\cfg[out_base] (n244),
    .\cfg[set_base] (n245),
    .\cfg[side_base] (n246),
    .\cfg[jmp_pin] (n247),
    .\cfg[out_count] (n248),
    .\cfg[set_count] (n249),
    .\cfg[side_n] (n250),
    .\cfg[side_opt] (n251),
    .\cfg[in_right] (n252),
    .\cfg[out_right] (n253),
    .\cfg[pair] (n254),
    .\cfg[wrap_top] (n255),
    .\cfg[wrap_bottom] (n256),
    .\cfg[push_thresh] (n257),
    .\cfg[pull_thresh] (n258),
    .\cfg[nco_inc] (n259),
    .\cfg[lc_poly] (n260),
    .\cfg[lc_msb] (n261),
    .\cfg[lc_out] (n262),
    .\cfg[lc_in] (n263),
    .\cfg[lc_nrzi] (n264),
    .\cfg[lc_diff] (n265),
    .\cfg[lc_ones] (n266),
    .\cfg[lc_stuff] (n267),
    .\cfg[pll_on] (n268),
    .\cfg[pll_p] (n269),
    .\cfg[pll_i] (n270),
    .enable(n271),
    .restart(n272),
    .start_pc(n273),
    .instr(n275),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n282),
    .tx_data(tx_word),
    .rx_pop(n284),
    .pc_out(\eng_g[3]_u_eng.pc_out ),
    .out_mask(\eng_g[3]_u_eng.out_mask ),
    .out_val(\eng_g[3]_u_eng.out_val ),
    .dir_mask(\eng_g[3]_u_eng.dir_mask ),
    .dir_val(\eng_g[3]_u_eng.dir_val ),
    .irq_set(\eng_g[3]_u_eng.irq_set ),
    .irq_clr(\eng_g[3]_u_eng.irq_clr ),
    .tx_level(\eng_g[3]_u_eng.tx_level ),
    .rx_data(\eng_g[3]_u_eng.rx_data ),
    .rx_level(\eng_g[3]_u_eng.rx_level ),
    .pc_dbg(\eng_g[3]_u_eng.pc_dbg ),
    .f_dbg(\eng_g[3]_u_eng.f_dbg ));
  /*# pemu_top.vhdl:170:9 */
  assign n243 = cfg[4:0]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n244 = cfg[9:5]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n245 = cfg[14:10]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n246 = cfg[19:15]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n247 = cfg[24:20]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n248 = cfg[30:25]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n249 = cfg[33:31]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n250 = cfg[35:34]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n251 = cfg[36]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n252 = cfg[37]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n253 = cfg[38]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n254 = cfg[39]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n255 = cfg[45:40]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n256 = cfg[51:46]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n257 = cfg[57:52]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n258 = cfg[63:58]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n259 = cfg[95:64]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n260 = cfg[127:96]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n261 = cfg[128]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n262 = cfg[129]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n263 = cfg[130]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n264 = cfg[131]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n265 = cfg[132]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n266 = cfg[133]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n267 = cfg[136:134]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n268 = cfg[137]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n269 = cfg[141:138]; // extract
  /*# pemu_top.vhdl:170:9 */
  assign n270 = cfg[145:142]; // extract
  /*# pemu_top.vhdl:173:33 */
  assign n271 = enable[3]; // extract
  /*# pemu_top.vhdl:173:56 */
  assign n272 = restart[3]; // extract
  /*# pemu_top.vhdl:173:81 */
  assign n273 = start_pc[5:0]; // extract
  /*# pemu_top.vhdl:174:56 */
  assign n275 = instr_arr[15:0]; // extract
  /*# pemu_top.vhdl:179:35 */
  assign n282 = tx_push[3]; // extract
  /*# pemu_top.vhdl:180:33 */
  assign n284 = rx_pop[3]; // extract
  /*# pemu_top.vhdl:185:63 */
  assign n289 = addr[6:5]; // extract
  /*# pemu_top.vhdl:185:48 */
  assign n292 = 2'b11 - n289;
  /*# pemu_top.vhdl:185:31 */
  assign n295 = {wdat, n2045};
  /*# pemu_top.vhdl:115:13 */
  assign n303 = addr[15:8]; // extract
  /*# pemu_top.vhdl:115:27 */
  assign n305 = n303 == 8'b10000001;
  /*# pemu_top.vhdl:115:40 */
  assign n306 = addr[7]; // extract
  /*# pemu_top.vhdl:115:44 */
  assign n307 = ~n306;
  /*# pemu_top.vhdl:115:35 */
  assign n308 = n307 & n305;
  /*# pemu_top.vhdl:116:32 */
  assign n309 = addr[6:5]; // extract
  /*# pemu_top.vhdl:116:20 */
  assign n310 = {29'b0, n309};  // uext
  /*# pemu_top.vhdl:116:13 */
  assign n311 = {1'b0, n310};  // uext
  /*# pemu_top.vhdl:115:9 */
  assign n314 = n308 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:115:9 */
  assign n320 = n308 ? n311 : 32'bX;
  /*# pemu_top.vhdl:118:9 */
  assign n326 = n314 ? 32'b11111111111111111111111111111111 : n320;
  /*# pemu_top.vhdl:194:14 */
  assign n328 = $signed(n326) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:195:33 */
  assign n329 = addr[4:0]; // extract
  /*# pemu_top.vhdl:195:46 */
  assign n330 = {26'b0, n329};  // uext
  /*# pemu_top.vhdl:195:46 */
  assign n332 = n330 == 31'b0000000000000000000000000001001;
  /*# pemu_top.vhdl:195:25 */
  assign n333 = n332 & we;
  /*# pemu_top.vhdl:196:25 */
  assign n334 = n326[1:0];  // trunc
  /*# pemu_top.vhdl:195:13 */
  assign n340 = n333 ? n2062 : 4'b0000;
  /*# pemu_top.vhdl:198:33 */
  assign n341 = addr[4:0]; // extract
  /*# pemu_top.vhdl:198:46 */
  assign n342 = {26'b0, n341};  // uext
  /*# pemu_top.vhdl:198:46 */
  assign n344 = n342 == 31'b0000000000000000000000000001010;
  /*# pemu_top.vhdl:198:25 */
  assign n345 = n344 & re;
  /*# pemu_top.vhdl:199:24 */
  assign n346 = n326[1:0];  // trunc
  /*# pemu_top.vhdl:198:13 */
  assign n352 = n345 ? n2079 : 4'b0000;
  /*# pemu_top.vhdl:201:33 */
  assign n353 = addr[4:0]; // extract
  /*# pemu_top.vhdl:201:46 */
  assign n354 = {26'b0, n353};  // uext
  /*# pemu_top.vhdl:201:46 */
  assign n356 = n354 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:201:25 */
  assign n357 = n356 & we;
  /*# pemu_top.vhdl:202:25 */
  assign n358 = n326[1:0];  // trunc
  /*# pemu_top.vhdl:202:35 */
  assign n360 = wdat[1]; // extract
  /*# pemu_top.vhdl:201:13 */
  assign n364 = n357 ? n2096 : 4'b0000;
  /*# pemu_top.vhdl:194:9 */
  assign n366 = n328 ? n364 : 4'b0000;
  /*# pemu_top.vhdl:194:9 */
  assign n369 = n328 ? n340 : 4'b0000;
  /*# pemu_top.vhdl:194:9 */
  assign n372 = n328 ? n352 : 4'b0000;
  /*# pemu_top.vhdl:213:16 */
  assign n381 = ~rst;
  /*# pemu_top.vhdl:228:22 */
  assign n384 = tb + 48'b000000000000000000000000000000000000000000000001;
  /*# pemu_top.vhdl:235:36 */
  assign n385 = om[127:96]; // extract
  /*# pemu_top.vhdl:235:30 */
  assign n386 = ~n385;
  /*# pemu_top.vhdl:235:26 */
  assign n387 = pin_out & n386;
  /*# pemu_top.vhdl:235:47 */
  assign n388 = ov[127:96]; // extract
  /*# pemu_top.vhdl:235:57 */
  assign n389 = om[127:96]; // extract
  /*# pemu_top.vhdl:235:51 */
  assign n390 = n388 & n389;
  /*# pemu_top.vhdl:235:41 */
  assign n391 = n387 | n390;
  /*# pemu_top.vhdl:236:37 */
  assign n392 = dm[127:96]; // extract
  /*# pemu_top.vhdl:236:31 */
  assign n393 = ~n392;
  /*# pemu_top.vhdl:236:27 */
  assign n394 = pin_dir & n393;
  /*# pemu_top.vhdl:236:48 */
  assign n395 = dv[127:96]; // extract
  /*# pemu_top.vhdl:236:58 */
  assign n396 = dm[127:96]; // extract
  /*# pemu_top.vhdl:236:52 */
  assign n397 = n395 & n396;
  /*# pemu_top.vhdl:236:42 */
  assign n398 = n394 | n397;
  /*# pemu_top.vhdl:237:37 */
  assign n399 = iset[31:24]; // extract
  /*# pemu_top.vhdl:237:30 */
  assign n400 = irq | n399;
  /*# pemu_top.vhdl:235:36 */
  assign n401 = om[95:64]; // extract
  /*# pemu_top.vhdl:235:30 */
  assign n402 = ~n401;
  /*# pemu_top.vhdl:235:26 */
  assign n403 = n391 & n402;
  /*# pemu_top.vhdl:235:47 */
  assign n404 = ov[95:64]; // extract
  /*# pemu_top.vhdl:235:57 */
  assign n405 = om[95:64]; // extract
  /*# pemu_top.vhdl:235:51 */
  assign n406 = n404 & n405;
  /*# pemu_top.vhdl:235:41 */
  assign n407 = n403 | n406;
  /*# pemu_top.vhdl:236:37 */
  assign n408 = dm[95:64]; // extract
  /*# pemu_top.vhdl:236:31 */
  assign n409 = ~n408;
  /*# pemu_top.vhdl:236:27 */
  assign n410 = n398 & n409;
  /*# pemu_top.vhdl:236:48 */
  assign n411 = dv[95:64]; // extract
  /*# pemu_top.vhdl:236:58 */
  assign n412 = dm[95:64]; // extract
  /*# pemu_top.vhdl:236:52 */
  assign n413 = n411 & n412;
  /*# pemu_top.vhdl:236:42 */
  assign n414 = n410 | n413;
  /*# pemu_top.vhdl:237:37 */
  assign n415 = iset[23:16]; // extract
  /*# pemu_top.vhdl:237:30 */
  assign n416 = n400 | n415;
  /*# pemu_top.vhdl:235:36 */
  assign n417 = om[63:32]; // extract
  /*# pemu_top.vhdl:235:30 */
  assign n418 = ~n417;
  /*# pemu_top.vhdl:235:26 */
  assign n419 = n407 & n418;
  /*# pemu_top.vhdl:235:47 */
  assign n420 = ov[63:32]; // extract
  /*# pemu_top.vhdl:235:57 */
  assign n421 = om[63:32]; // extract
  /*# pemu_top.vhdl:235:51 */
  assign n422 = n420 & n421;
  /*# pemu_top.vhdl:235:41 */
  assign n423 = n419 | n422;
  /*# pemu_top.vhdl:236:37 */
  assign n424 = dm[63:32]; // extract
  /*# pemu_top.vhdl:236:31 */
  assign n425 = ~n424;
  /*# pemu_top.vhdl:236:27 */
  assign n426 = n414 & n425;
  /*# pemu_top.vhdl:236:48 */
  assign n427 = dv[63:32]; // extract
  /*# pemu_top.vhdl:236:58 */
  assign n428 = dm[63:32]; // extract
  /*# pemu_top.vhdl:236:52 */
  assign n429 = n427 & n428;
  /*# pemu_top.vhdl:236:42 */
  assign n430 = n426 | n429;
  /*# pemu_top.vhdl:237:37 */
  assign n431 = iset[15:8]; // extract
  /*# pemu_top.vhdl:237:30 */
  assign n432 = n416 | n431;
  /*# pemu_top.vhdl:235:36 */
  assign n433 = om[31:0]; // extract
  /*# pemu_top.vhdl:235:30 */
  assign n434 = ~n433;
  /*# pemu_top.vhdl:235:26 */
  assign n435 = n423 & n434;
  /*# pemu_top.vhdl:235:47 */
  assign n436 = ov[31:0]; // extract
  /*# pemu_top.vhdl:235:57 */
  assign n437 = om[31:0]; // extract
  /*# pemu_top.vhdl:235:51 */
  assign n438 = n436 & n437;
  /*# pemu_top.vhdl:235:41 */
  assign n439 = n435 | n438;
  /*# pemu_top.vhdl:236:37 */
  assign n440 = dm[31:0]; // extract
  /*# pemu_top.vhdl:236:31 */
  assign n441 = ~n440;
  /*# pemu_top.vhdl:236:27 */
  assign n442 = n430 & n441;
  /*# pemu_top.vhdl:236:48 */
  assign n443 = dv[31:0]; // extract
  /*# pemu_top.vhdl:236:58 */
  assign n444 = dm[31:0]; // extract
  /*# pemu_top.vhdl:236:52 */
  assign n445 = n443 & n444;
  /*# pemu_top.vhdl:236:42 */
  assign n446 = n442 | n445;
  /*# pemu_top.vhdl:237:37 */
  assign n447 = iset[7:0]; // extract
  /*# pemu_top.vhdl:237:30 */
  assign n448 = n432 | n447;
  /*# pemu_top.vhdl:240:42 */
  assign n449 = iclr[31:24]; // extract
  /*# pemu_top.vhdl:240:34 */
  assign n450 = ~n449;
  /*# pemu_top.vhdl:240:30 */
  assign n451 = n448 & n450;
  /*# pemu_top.vhdl:240:42 */
  assign n452 = iclr[23:16]; // extract
  /*# pemu_top.vhdl:240:34 */
  assign n453 = ~n452;
  /*# pemu_top.vhdl:240:30 */
  assign n454 = n451 & n453;
  /*# pemu_top.vhdl:240:42 */
  assign n455 = iclr[15:8]; // extract
  /*# pemu_top.vhdl:240:34 */
  assign n456 = ~n455;
  /*# pemu_top.vhdl:240:30 */
  assign n457 = n454 & n456;
  /*# pemu_top.vhdl:240:42 */
  assign n458 = iclr[7:0]; // extract
  /*# pemu_top.vhdl:240:34 */
  assign n459 = ~n458;
  /*# pemu_top.vhdl:240:30 */
  assign n460 = n457 & n459;
  /*# pemu_top.vhdl:244:22 */
  assign n461 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:245:21 */
  assign n463 = n461 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:246:21 */
  assign n465 = n461 == 31'b0000000000000001000000000010000;
  /*# pemu_top.vhdl:247:58 */
  assign n466 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:247:21 */
  assign n468 = n461 == 31'b0000000000000001000000000010001;
  /*# pemu_top.vhdl:248:21 */
  assign n470 = n461 == 31'b0000000000000001000000000010010;
  /*# pemu_top.vhdl:249:59 */
  assign n471 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:249:21 */
  assign n473 = n461 == 31'b0000000000000001000000000010011;
  /*# pemu_top.vhdl:250:21 */
  assign n475 = n461 == 31'b0000000000000001000000000010100;
  /*# pemu_top.vhdl:251:63 */
  assign n476 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:251:21 */
  assign n478 = n461 == 31'b0000000000000001000000000010101;
  /*# pemu_top.vhdl:252:52 */
  assign n479 = wdat[3:0]; // extract
  /*# pemu_top.vhdl:252:21 */
  assign n481 = n461 == 31'b0000000000000001000000000010110;
  /*# pemu_top.vhdl:244:17 */
  assign n482 = {n481, n478, n475, n473, n470, n468, n465, n463};
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n483 = scratch;
      8'b01000000: n483 = scratch;
      8'b00100000: n483 = scratch;
      8'b00010000: n483 = scratch;
      8'b00001000: n483 = scratch;
      8'b00000100: n483 = scratch;
      8'b00000010: n483 = scratch;
      8'b00000001: n483 = wdat;
      default: n483 = scratch;
    endcase
  /*# pemu_top.vhdl:70:30 */
  assign n484 = pin_od[15:0]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n485 = n484;
      8'b01000000: n485 = n484;
      8'b00100000: n485 = wdat;
      8'b00010000: n485 = n484;
      8'b00001000: n485 = n484;
      8'b00000100: n485 = n484;
      8'b00000010: n485 = n484;
      8'b00000001: n485 = n484;
      default: n485 = n484;
    endcase
  /*# pemu_top.vhdl:70:30 */
  assign n486 = pin_od[17:16]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n487 = n486;
      8'b01000000: n487 = n476;
      8'b00100000: n487 = n486;
      8'b00010000: n487 = n486;
      8'b00001000: n487 = n486;
      8'b00000100: n487 = n486;
      8'b00000010: n487 = n486;
      8'b00000001: n487 = n486;
      default: n487 = n486;
    endcase
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n488 = n479;
      8'b01000000: n488 = enable;
      8'b00100000: n488 = enable;
      8'b00010000: n488 = enable;
      8'b00001000: n488 = enable;
      8'b00000100: n488 = enable;
      8'b00000010: n488 = enable;
      8'b00000001: n488 = enable;
      default: n488 = enable;
    endcase
  /*# pemu_top.vhdl:208:18 */
  assign n489 = n439[15:0]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n490 = n489;
      8'b01000000: n490 = n489;
      8'b00100000: n490 = n489;
      8'b00010000: n490 = n489;
      8'b00001000: n490 = n489;
      8'b00000100: n490 = n489;
      8'b00000010: n490 = wdat;
      8'b00000001: n490 = n489;
      default: n490 = n489;
    endcase
  /*# pemu_top.vhdl:208:18 */
  assign n491 = n439[17:16]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n492 = n491;
      8'b01000000: n492 = n491;
      8'b00100000: n492 = n491;
      8'b00010000: n492 = n491;
      8'b00001000: n492 = n491;
      8'b00000100: n492 = n466;
      8'b00000010: n492 = n491;
      8'b00000001: n492 = n491;
      default: n492 = n491;
    endcase
  /*# pemu_top.vhdl:208:21 */
  assign n493 = n446[15:0]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n494 = n493;
      8'b01000000: n494 = n493;
      8'b00100000: n494 = n493;
      8'b00010000: n494 = n493;
      8'b00001000: n494 = wdat;
      8'b00000100: n494 = n493;
      8'b00000010: n494 = n493;
      8'b00000001: n494 = n493;
      default: n494 = n493;
    endcase
  /*# pemu_top.vhdl:208:21 */
  assign n495 = n446[17:16]; // extract
  /*# pemu_top.vhdl:244:17 */
  always @*
    case (n482)
      8'b10000000: n496 = n495;
      8'b01000000: n496 = n495;
      8'b00100000: n496 = n495;
      8'b00010000: n496 = n471;
      8'b00001000: n496 = n495;
      8'b00000100: n496 = n495;
      8'b00000010: n496 = n495;
      8'b00000001: n496 = n495;
      default: n496 = n495;
    endcase
  /*# pemu_top.vhdl:115:13 */
  assign n502 = addr[15:8]; // extract
  /*# pemu_top.vhdl:115:27 */
  assign n504 = n502 == 8'b10000001;
  /*# pemu_top.vhdl:115:40 */
  assign n505 = addr[7]; // extract
  /*# pemu_top.vhdl:115:44 */
  assign n506 = ~n505;
  /*# pemu_top.vhdl:115:35 */
  assign n507 = n506 & n504;
  /*# pemu_top.vhdl:116:32 */
  assign n508 = addr[6:5]; // extract
  /*# pemu_top.vhdl:116:20 */
  assign n509 = {29'b0, n508};  // uext
  /*# pemu_top.vhdl:116:13 */
  assign n510 = {1'b0, n509};  // uext
  /*# pemu_top.vhdl:115:9 */
  assign n513 = n507 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:115:9 */
  assign n519 = n507 ? n510 : 32'bX;
  /*# pemu_top.vhdl:118:9 */
  assign n525 = n513 ? 32'b11111111111111111111111111111111 : n519;
  /*# pemu_top.vhdl:256:22 */
  assign n527 = $signed(n525) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:257:41 */
  assign n528 = addr[4:0]; // extract
  /*# pemu_top.vhdl:257:26 */
  assign n529 = {26'b0, n528};  // uext
  /*# pemu_top.vhdl:259:36 */
  assign n530 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:259:48 */
  assign n532 = wdat[0]; // extract
  /*# pemu_top.vhdl:260:38 */
  assign n534 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:260:38 */
  assign n536 = 2'b11 - n534;
  /*# pemu_top.vhdl:260:45 */
  assign n538 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:258:25 */
  assign n541 = n529 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:262:33 */
  assign n542 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:262:33 */
  assign n544 = 2'b11 - n542;
  /*# pemu_top.vhdl:262:50 */
  assign n546 = wdat[4:0]; // extract
  /*# pemu_top.vhdl:263:33 */
  assign n548 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:263:33 */
  assign n550 = 2'b11 - n548;
  /*# pemu_top.vhdl:263:50 */
  assign n552 = wdat[9:5]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n554 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:264:33 */
  assign n556 = 2'b11 - n554;
  /*# pemu_top.vhdl:264:50 */
  assign n558 = wdat[15:10]; // extract
  /*# pemu_top.vhdl:261:25 */
  assign n561 = n529 == 31'b0000000000000000000000000000001;
  /*# pemu_top.vhdl:266:33 */
  assign n562 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:266:33 */
  assign n564 = 2'b11 - n562;
  /*# pemu_top.vhdl:266:50 */
  assign n566 = wdat[4:0]; // extract
  /*# pemu_top.vhdl:267:33 */
  assign n568 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:267:33 */
  assign n570 = 2'b11 - n568;
  /*# pemu_top.vhdl:267:50 */
  assign n572 = wdat[7:5]; // extract
  /*# pemu_top.vhdl:268:33 */
  assign n574 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:268:33 */
  assign n576 = 2'b11 - n574;
  /*# pemu_top.vhdl:268:50 */
  assign n578 = wdat[12:8]; // extract
  /*# pemu_top.vhdl:269:33 */
  assign n580 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:269:33 */
  assign n582 = 2'b11 - n580;
  /*# pemu_top.vhdl:269:50 */
  assign n584 = wdat[14:13]; // extract
  /*# pemu_top.vhdl:265:25 */
  assign n587 = n529 == 31'b0000000000000000000000000000010;
  /*# pemu_top.vhdl:271:33 */
  assign n588 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:271:33 */
  assign n590 = 2'b11 - n588;
  /*# pemu_top.vhdl:271:53 */
  assign n592 = wdat[0]; // extract
  /*# pemu_top.vhdl:272:33 */
  assign n594 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:272:33 */
  assign n596 = 2'b11 - n594;
  /*# pemu_top.vhdl:272:53 */
  assign n598 = wdat[1]; // extract
  /*# pemu_top.vhdl:273:33 */
  assign n600 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:273:33 */
  assign n602 = 2'b11 - n600;
  /*# pemu_top.vhdl:273:53 */
  assign n604 = wdat[2]; // extract
  /*# pemu_top.vhdl:274:33 */
  assign n606 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:274:33 */
  assign n608 = 2'b11 - n606;
  /*# pemu_top.vhdl:274:53 */
  assign n610 = wdat[3]; // extract
  /*# pemu_top.vhdl:275:33 */
  assign n612 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:275:33 */
  assign n614 = 2'b11 - n612;
  /*# pemu_top.vhdl:275:50 */
  assign n616 = wdat[8:4]; // extract
  /*# pemu_top.vhdl:270:25 */
  assign n619 = n529 == 31'b0000000000000000000000000000011;
  /*# pemu_top.vhdl:277:33 */
  assign n620 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:277:33 */
  assign n622 = 2'b11 - n620;
  /*# pemu_top.vhdl:277:52 */
  assign n624 = wdat[5:0]; // extract
  /*# pemu_top.vhdl:278:33 */
  assign n626 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:278:33 */
  assign n628 = 2'b11 - n626;
  /*# pemu_top.vhdl:278:52 */
  assign n630 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:276:25 */
  assign n633 = n529 == 31'b0000000000000000000000000000100;
  /*# pemu_top.vhdl:280:33 */
  assign n634 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:280:33 */
  assign n636 = 2'b11 - n634;
  /*# pemu_top.vhdl:280:52 */
  assign n638 = wdat[5:0]; // extract
  /*# pemu_top.vhdl:281:33 */
  assign n640 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:281:33 */
  assign n642 = 2'b11 - n640;
  /*# pemu_top.vhdl:281:52 */
  assign n644 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:279:25 */
  assign n647 = n529 == 31'b0000000000000000000000000000101;
  /*# pemu_top.vhdl:282:39 */
  assign n648 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:282:39 */
  assign n650 = 2'b11 - n648;
  /*# pemu_top.vhdl:282:25 */
  assign n654 = n529 == 31'b0000000000000000000000000000110;
  /*# pemu_top.vhdl:283:39 */
  assign n655 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:283:39 */
  assign n657 = 2'b11 - n655;
  /*# pemu_top.vhdl:283:25 */
  assign n661 = n529 == 31'b0000000000000000000000000000111;
  /*# pemu_top.vhdl:284:41 */
  assign n662 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:284:41 */
  assign n664 = 2'b11 - n662;
  /*# pemu_top.vhdl:284:25 */
  assign n668 = n529 == 31'b0000000000000000000000000001000;
  /*# pemu_top.vhdl:285:40 */
  assign n669 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:285:40 */
  assign n671 = 2'b11 - n669;
  /*# pemu_top.vhdl:285:25 */
  assign n675 = n529 == 31'b0000000000000000000000000001101;
  /*# pemu_top.vhdl:286:40 */
  assign n676 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:286:40 */
  assign n678 = 2'b11 - n676;
  /*# pemu_top.vhdl:286:25 */
  assign n682 = n529 == 31'b0000000000000000000000000001110;
  /*# pemu_top.vhdl:288:33 */
  assign n683 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:288:33 */
  assign n685 = 2'b11 - n683;
  /*# pemu_top.vhdl:288:52 */
  assign n687 = wdat[0]; // extract
  /*# pemu_top.vhdl:289:33 */
  assign n689 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:289:33 */
  assign n691 = 2'b11 - n689;
  /*# pemu_top.vhdl:289:52 */
  assign n693 = wdat[1]; // extract
  /*# pemu_top.vhdl:290:33 */
  assign n695 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:290:33 */
  assign n697 = 2'b11 - n695;
  /*# pemu_top.vhdl:290:52 */
  assign n699 = wdat[2]; // extract
  /*# pemu_top.vhdl:291:33 */
  assign n701 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:291:33 */
  assign n703 = 2'b11 - n701;
  /*# pemu_top.vhdl:291:52 */
  assign n705 = wdat[3]; // extract
  /*# pemu_top.vhdl:292:33 */
  assign n707 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:292:33 */
  assign n709 = 2'b11 - n707;
  /*# pemu_top.vhdl:292:52 */
  assign n711 = wdat[4]; // extract
  /*# pemu_top.vhdl:293:33 */
  assign n713 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:293:33 */
  assign n715 = 2'b11 - n713;
  /*# pemu_top.vhdl:293:52 */
  assign n717 = wdat[5]; // extract
  /*# pemu_top.vhdl:294:33 */
  assign n719 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:294:33 */
  assign n721 = 2'b11 - n719;
  /*# pemu_top.vhdl:294:49 */
  assign n723 = wdat[8:6]; // extract
  /*# pemu_top.vhdl:287:25 */
  assign n726 = n529 == 31'b0000000000000000000000000001111;
  /*# pemu_top.vhdl:296:33 */
  assign n727 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:296:33 */
  assign n729 = 2'b11 - n727;
  /*# pemu_top.vhdl:296:47 */
  assign n731 = wdat[3:0]; // extract
  /*# pemu_top.vhdl:297:33 */
  assign n733 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:297:33 */
  assign n735 = 2'b11 - n733;
  /*# pemu_top.vhdl:297:47 */
  assign n737 = wdat[7:4]; // extract
  /*# pemu_top.vhdl:298:33 */
  assign n739 = n525[1:0];  // trunc
  /*# pemu_top.vhdl:298:33 */
  assign n741 = 2'b11 - n739;
  /*# pemu_top.vhdl:298:50 */
  assign n743 = wdat[8]; // extract
  /*# pemu_top.vhdl:295:25 */
  assign n746 = n529 == 31'b0000000000000000000000000010000;
  /*# pemu_top.vhdl:257:21 */
  assign n747 = {n746, n726, n682, n675, n668, n661, n654, n647, n633, n619, n587, n561, n541};
  /*# pemu_top.vhdl:257:21 */
  always @*
    case (n747)
      13'b1000000000000: n748 = n2805;
      13'b0100000000000: n748 = n2740;
      13'b0010000000000: n748 = n2586;
      13'b0001000000000: n748 = n2564;
      13'b0000100000000: n748 = cfg;
      13'b0000010000000: n748 = n2525;
      13'b0000001000000: n748 = n2503;
      13'b0000000100000: n748 = n2481;
      13'b0000000010000: n748 = n2437;
      13'b0000000001000: n748 = n2393;
      13'b0000000000100: n748 = n2283;
      13'b0000000000010: n748 = n2195;
      13'b0000000000001: n748 = cfg;
      default: n748 = cfg;
    endcase
  /*# pemu_top.vhdl:257:21 */
  always @*
    case (n747)
      13'b1000000000000: n749 = n488;
      13'b0100000000000: n749 = n488;
      13'b0010000000000: n749 = n488;
      13'b0001000000000: n749 = n488;
      13'b0000100000000: n749 = n488;
      13'b0000010000000: n749 = n488;
      13'b0000001000000: n749 = n488;
      13'b0000000100000: n749 = n488;
      13'b0000000010000: n749 = n488;
      13'b0000000001000: n749 = n488;
      13'b0000000000100: n749 = n488;
      13'b0000000000010: n749 = n488;
      13'b0000000000001: n749 = n2113;
      default: n749 = n488;
    endcase
  /*# pemu_top.vhdl:257:21 */
  always @*
    case (n747)
      13'b1000000000000: n750 = start_pc;
      13'b0100000000000: n750 = start_pc;
      13'b0010000000000: n750 = start_pc;
      13'b0001000000000: n750 = start_pc;
      13'b0000100000000: n750 = start_pc;
      13'b0000010000000: n750 = start_pc;
      13'b0000001000000: n750 = start_pc;
      13'b0000000100000: n750 = start_pc;
      13'b0000000010000: n750 = start_pc;
      13'b0000000001000: n750 = start_pc;
      13'b0000000000100: n750 = start_pc;
      13'b0000000000010: n750 = start_pc;
      13'b0000000000001: n750 = n2130;
      default: n750 = start_pc;
    endcase
  /*# pemu_top.vhdl:257:21 */
  always @*
    case (n747)
      13'b1000000000000: n751 = tx_lo;
      13'b0100000000000: n751 = tx_lo;
      13'b0010000000000: n751 = tx_lo;
      13'b0001000000000: n751 = tx_lo;
      13'b0000100000000: n751 = n2542;
      13'b0000010000000: n751 = tx_lo;
      13'b0000001000000: n751 = tx_lo;
      13'b0000000100000: n751 = tx_lo;
      13'b0000000010000: n751 = tx_lo;
      13'b0000000001000: n751 = tx_lo;
      13'b0000000000100: n751 = tx_lo;
      13'b0000000000010: n751 = tx_lo;
      13'b0000000000001: n751 = tx_lo;
      default: n751 = tx_lo;
    endcase
  /*# pemu_top.vhdl:256:17 */
  assign n753 = n527 ? n749 : n488;
  /*# pemu_top.vhdl:243:13 */
  assign n757 = {n487, n485};
  /*# pemu_top.vhdl:70:30 */
  assign n758 = pin_od[17:0]; // extract
  /*# pemu_top.vhdl:243:13 */
  assign n759 = we ? n757 : n758;
  /*# pemu_top.vhdl:243:13 */
  assign n760 = n527 & we;
  /*# pemu_top.vhdl:243:13 */
  assign n762 = n527 & we;
  /*# pemu_top.vhdl:243:13 */
  assign n763 = n527 & we;
  /*# pemu_top.vhdl:243:13 */
  assign n764 = {n492, n490};
  /*# pemu_top.vhdl:208:18 */
  assign n765 = n439[17:0]; // extract
  /*# pemu_top.vhdl:243:13 */
  assign n766 = we ? n764 : n765;
  /*# pemu_top.vhdl:208:18 */
  assign n767 = n439[31:18]; // extract
  /*# pemu_top.vhdl:243:13 */
  assign n768 = {n496, n494};
  /*# pemu_top.vhdl:208:21 */
  assign n769 = n446[17:0]; // extract
  /*# pemu_top.vhdl:243:13 */
  assign n770 = we ? n768 : n769;
  /*# pemu_top.vhdl:208:21 */
  assign n771 = n446[31:18]; // extract
  /*# pemu_top.vhdl:208:18 */
  assign n773 = {n767, n766};
  /*# pemu_top.vhdl:208:21 */
  assign n774 = {n771, n770};
  /*# pemu_top.vhdl:311:31 */
  assign n777 = snap == 192'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  /*# pemu_top.vhdl:105:17 */
  assign n785 = snap[23]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n788 = n785 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n790 = snap[22]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n792 = n788 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n793 = n790 ? n792 : n788;
  /*# pemu_top.vhdl:105:17 */
  assign n794 = snap[21]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n796 = n793 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n797 = n794 ? n796 : n793;
  /*# pemu_top.vhdl:105:17 */
  assign n798 = snap[20]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n800 = n797 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n801 = n798 ? n800 : n797;
  /*# pemu_top.vhdl:105:17 */
  assign n802 = snap[19]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n804 = n801 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n805 = n802 ? n804 : n801;
  /*# pemu_top.vhdl:105:17 */
  assign n806 = snap[18]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n808 = n805 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n809 = n806 ? n808 : n805;
  /*# pemu_top.vhdl:105:17 */
  assign n810 = snap[17]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n812 = n809 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n813 = n810 ? n812 : n809;
  /*# pemu_top.vhdl:105:17 */
  assign n814 = snap[16]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n816 = n813 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n817 = n814 ? n816 : n813;
  /*# pemu_top.vhdl:105:17 */
  assign n818 = snap[15]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n820 = n817 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n821 = n818 ? n820 : n817;
  /*# pemu_top.vhdl:105:17 */
  assign n822 = snap[14]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n824 = n821 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n825 = n822 ? n824 : n821;
  /*# pemu_top.vhdl:105:17 */
  assign n826 = snap[13]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n828 = n825 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n829 = n826 ? n828 : n825;
  /*# pemu_top.vhdl:105:17 */
  assign n830 = snap[12]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n832 = n829 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n833 = n830 ? n832 : n829;
  /*# pemu_top.vhdl:105:17 */
  assign n834 = snap[11]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n836 = n833 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n837 = n834 ? n836 : n833;
  /*# pemu_top.vhdl:105:17 */
  assign n838 = snap[10]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n840 = n837 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n841 = n838 ? n840 : n837;
  /*# pemu_top.vhdl:105:17 */
  assign n842 = snap[9]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n844 = n841 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n845 = n842 ? n844 : n841;
  /*# pemu_top.vhdl:105:17 */
  assign n846 = snap[8]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n848 = n845 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n849 = n846 ? n848 : n845;
  /*# pemu_top.vhdl:105:17 */
  assign n850 = snap[7]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n852 = n849 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n853 = n850 ? n852 : n849;
  /*# pemu_top.vhdl:105:17 */
  assign n854 = snap[6]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n856 = n853 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n857 = n854 ? n856 : n853;
  /*# pemu_top.vhdl:105:17 */
  assign n858 = snap[5]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n860 = n857 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n861 = n858 ? n860 : n857;
  /*# pemu_top.vhdl:105:17 */
  assign n862 = snap[4]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n864 = n861 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n865 = n862 ? n864 : n861;
  /*# pemu_top.vhdl:105:17 */
  assign n866 = snap[3]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n868 = n865 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n869 = n866 ? n868 : n865;
  /*# pemu_top.vhdl:105:17 */
  assign n870 = snap[2]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n872 = n869 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n873 = n870 ? n872 : n869;
  /*# pemu_top.vhdl:105:17 */
  assign n874 = snap[1]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n876 = n873 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n877 = n874 ? n876 : n873;
  /*# pemu_top.vhdl:105:17 */
  assign n878 = snap[0]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n880 = n877 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n881 = n878 ? n880 : n877;
  /*# pemu_top.vhdl:105:17 */
  assign n889 = snap[47]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n892 = n889 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n894 = snap[46]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n896 = n892 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n897 = n894 ? n896 : n892;
  /*# pemu_top.vhdl:105:17 */
  assign n898 = snap[45]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n900 = n897 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n901 = n898 ? n900 : n897;
  /*# pemu_top.vhdl:105:17 */
  assign n902 = snap[44]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n904 = n901 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n905 = n902 ? n904 : n901;
  /*# pemu_top.vhdl:105:17 */
  assign n906 = snap[43]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n908 = n905 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n909 = n906 ? n908 : n905;
  /*# pemu_top.vhdl:105:17 */
  assign n910 = snap[42]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n912 = n909 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n913 = n910 ? n912 : n909;
  /*# pemu_top.vhdl:105:17 */
  assign n914 = snap[41]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n916 = n913 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n917 = n914 ? n916 : n913;
  /*# pemu_top.vhdl:105:17 */
  assign n918 = snap[40]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n920 = n917 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n921 = n918 ? n920 : n917;
  /*# pemu_top.vhdl:105:17 */
  assign n922 = snap[39]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n924 = n921 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n925 = n922 ? n924 : n921;
  /*# pemu_top.vhdl:105:17 */
  assign n926 = snap[38]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n928 = n925 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n929 = n926 ? n928 : n925;
  /*# pemu_top.vhdl:105:17 */
  assign n930 = snap[37]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n932 = n929 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n933 = n930 ? n932 : n929;
  /*# pemu_top.vhdl:105:17 */
  assign n934 = snap[36]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n936 = n933 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n937 = n934 ? n936 : n933;
  /*# pemu_top.vhdl:105:17 */
  assign n938 = snap[35]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n940 = n937 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n941 = n938 ? n940 : n937;
  /*# pemu_top.vhdl:105:17 */
  assign n942 = snap[34]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n944 = n941 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n945 = n942 ? n944 : n941;
  /*# pemu_top.vhdl:105:17 */
  assign n946 = snap[33]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n948 = n945 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n949 = n946 ? n948 : n945;
  /*# pemu_top.vhdl:105:17 */
  assign n950 = snap[32]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n952 = n949 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n953 = n950 ? n952 : n949;
  /*# pemu_top.vhdl:105:17 */
  assign n954 = snap[31]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n956 = n953 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n957 = n954 ? n956 : n953;
  /*# pemu_top.vhdl:105:17 */
  assign n958 = snap[30]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n960 = n957 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n961 = n958 ? n960 : n957;
  /*# pemu_top.vhdl:105:17 */
  assign n962 = snap[29]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n964 = n961 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n965 = n962 ? n964 : n961;
  /*# pemu_top.vhdl:105:17 */
  assign n966 = snap[28]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n968 = n965 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n969 = n966 ? n968 : n965;
  /*# pemu_top.vhdl:105:17 */
  assign n970 = snap[27]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n972 = n969 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n973 = n970 ? n972 : n969;
  /*# pemu_top.vhdl:105:17 */
  assign n974 = snap[26]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n976 = n973 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n977 = n974 ? n976 : n973;
  /*# pemu_top.vhdl:105:17 */
  assign n978 = snap[25]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n980 = n977 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n981 = n978 ? n980 : n977;
  /*# pemu_top.vhdl:105:17 */
  assign n982 = snap[24]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n984 = n981 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n985 = n982 ? n984 : n981;
  /*# pemu_top.vhdl:105:17 */
  assign n993 = snap[71]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n996 = n993 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n998 = snap[70]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1000 = n996 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1001 = n998 ? n1000 : n996;
  /*# pemu_top.vhdl:105:17 */
  assign n1002 = snap[69]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1004 = n1001 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1005 = n1002 ? n1004 : n1001;
  /*# pemu_top.vhdl:105:17 */
  assign n1006 = snap[68]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1008 = n1005 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1009 = n1006 ? n1008 : n1005;
  /*# pemu_top.vhdl:105:17 */
  assign n1010 = snap[67]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1012 = n1009 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1013 = n1010 ? n1012 : n1009;
  /*# pemu_top.vhdl:105:17 */
  assign n1014 = snap[66]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1016 = n1013 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1017 = n1014 ? n1016 : n1013;
  /*# pemu_top.vhdl:105:17 */
  assign n1018 = snap[65]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1020 = n1017 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1021 = n1018 ? n1020 : n1017;
  /*# pemu_top.vhdl:105:17 */
  assign n1022 = snap[64]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1024 = n1021 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1025 = n1022 ? n1024 : n1021;
  /*# pemu_top.vhdl:105:17 */
  assign n1026 = snap[63]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1028 = n1025 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1029 = n1026 ? n1028 : n1025;
  /*# pemu_top.vhdl:105:17 */
  assign n1030 = snap[62]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1032 = n1029 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1033 = n1030 ? n1032 : n1029;
  /*# pemu_top.vhdl:105:17 */
  assign n1034 = snap[61]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1036 = n1033 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1037 = n1034 ? n1036 : n1033;
  /*# pemu_top.vhdl:105:17 */
  assign n1038 = snap[60]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1040 = n1037 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1041 = n1038 ? n1040 : n1037;
  /*# pemu_top.vhdl:105:17 */
  assign n1042 = snap[59]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1044 = n1041 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1045 = n1042 ? n1044 : n1041;
  /*# pemu_top.vhdl:105:17 */
  assign n1046 = snap[58]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1048 = n1045 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1049 = n1046 ? n1048 : n1045;
  /*# pemu_top.vhdl:105:17 */
  assign n1050 = snap[57]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1052 = n1049 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1053 = n1050 ? n1052 : n1049;
  /*# pemu_top.vhdl:105:17 */
  assign n1054 = snap[56]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1056 = n1053 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1057 = n1054 ? n1056 : n1053;
  /*# pemu_top.vhdl:105:17 */
  assign n1058 = snap[55]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1060 = n1057 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1061 = n1058 ? n1060 : n1057;
  /*# pemu_top.vhdl:105:17 */
  assign n1062 = snap[54]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1064 = n1061 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1065 = n1062 ? n1064 : n1061;
  /*# pemu_top.vhdl:105:17 */
  assign n1066 = snap[53]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1068 = n1065 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1069 = n1066 ? n1068 : n1065;
  /*# pemu_top.vhdl:105:17 */
  assign n1070 = snap[52]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1072 = n1069 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1073 = n1070 ? n1072 : n1069;
  /*# pemu_top.vhdl:105:17 */
  assign n1074 = snap[51]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1076 = n1073 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1077 = n1074 ? n1076 : n1073;
  /*# pemu_top.vhdl:105:17 */
  assign n1078 = snap[50]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1080 = n1077 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1081 = n1078 ? n1080 : n1077;
  /*# pemu_top.vhdl:105:17 */
  assign n1082 = snap[49]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1084 = n1081 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1085 = n1082 ? n1084 : n1081;
  /*# pemu_top.vhdl:105:17 */
  assign n1086 = snap[48]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1088 = n1085 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1089 = n1086 ? n1088 : n1085;
  /*# pemu_top.vhdl:105:17 */
  assign n1097 = snap[95]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n1100 = n1097 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n1102 = snap[94]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1104 = n1100 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1105 = n1102 ? n1104 : n1100;
  /*# pemu_top.vhdl:105:17 */
  assign n1106 = snap[93]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1108 = n1105 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1109 = n1106 ? n1108 : n1105;
  /*# pemu_top.vhdl:105:17 */
  assign n1110 = snap[92]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1112 = n1109 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1113 = n1110 ? n1112 : n1109;
  /*# pemu_top.vhdl:105:17 */
  assign n1114 = snap[91]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1116 = n1113 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1117 = n1114 ? n1116 : n1113;
  /*# pemu_top.vhdl:105:17 */
  assign n1118 = snap[90]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1120 = n1117 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1121 = n1118 ? n1120 : n1117;
  /*# pemu_top.vhdl:105:17 */
  assign n1122 = snap[89]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1124 = n1121 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1125 = n1122 ? n1124 : n1121;
  /*# pemu_top.vhdl:105:17 */
  assign n1126 = snap[88]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1128 = n1125 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1129 = n1126 ? n1128 : n1125;
  /*# pemu_top.vhdl:105:17 */
  assign n1130 = snap[87]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1132 = n1129 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1133 = n1130 ? n1132 : n1129;
  /*# pemu_top.vhdl:105:17 */
  assign n1134 = snap[86]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1136 = n1133 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1137 = n1134 ? n1136 : n1133;
  /*# pemu_top.vhdl:105:17 */
  assign n1138 = snap[85]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1140 = n1137 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1141 = n1138 ? n1140 : n1137;
  /*# pemu_top.vhdl:105:17 */
  assign n1142 = snap[84]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1144 = n1141 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1145 = n1142 ? n1144 : n1141;
  /*# pemu_top.vhdl:105:17 */
  assign n1146 = snap[83]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1148 = n1145 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1149 = n1146 ? n1148 : n1145;
  /*# pemu_top.vhdl:105:17 */
  assign n1150 = snap[82]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1152 = n1149 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1153 = n1150 ? n1152 : n1149;
  /*# pemu_top.vhdl:105:17 */
  assign n1154 = snap[81]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1156 = n1153 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1157 = n1154 ? n1156 : n1153;
  /*# pemu_top.vhdl:105:17 */
  assign n1158 = snap[80]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1160 = n1157 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1161 = n1158 ? n1160 : n1157;
  /*# pemu_top.vhdl:105:17 */
  assign n1162 = snap[79]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1164 = n1161 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1165 = n1162 ? n1164 : n1161;
  /*# pemu_top.vhdl:105:17 */
  assign n1166 = snap[78]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1168 = n1165 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1169 = n1166 ? n1168 : n1165;
  /*# pemu_top.vhdl:105:17 */
  assign n1170 = snap[77]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1172 = n1169 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1173 = n1170 ? n1172 : n1169;
  /*# pemu_top.vhdl:105:17 */
  assign n1174 = snap[76]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1176 = n1173 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1177 = n1174 ? n1176 : n1173;
  /*# pemu_top.vhdl:105:17 */
  assign n1178 = snap[75]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1180 = n1177 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1181 = n1178 ? n1180 : n1177;
  /*# pemu_top.vhdl:105:17 */
  assign n1182 = snap[74]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1184 = n1181 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1185 = n1182 ? n1184 : n1181;
  /*# pemu_top.vhdl:105:17 */
  assign n1186 = snap[73]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1188 = n1185 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1189 = n1186 ? n1188 : n1185;
  /*# pemu_top.vhdl:105:17 */
  assign n1190 = snap[72]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1192 = n1189 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1193 = n1190 ? n1192 : n1189;
  /*# pemu_top.vhdl:105:17 */
  assign n1201 = snap[119]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n1204 = n1201 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n1206 = snap[118]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1208 = n1204 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1209 = n1206 ? n1208 : n1204;
  /*# pemu_top.vhdl:105:17 */
  assign n1210 = snap[117]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1212 = n1209 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1213 = n1210 ? n1212 : n1209;
  /*# pemu_top.vhdl:105:17 */
  assign n1214 = snap[116]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1216 = n1213 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1217 = n1214 ? n1216 : n1213;
  /*# pemu_top.vhdl:105:17 */
  assign n1218 = snap[115]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1220 = n1217 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1221 = n1218 ? n1220 : n1217;
  /*# pemu_top.vhdl:105:17 */
  assign n1222 = snap[114]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1224 = n1221 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1225 = n1222 ? n1224 : n1221;
  /*# pemu_top.vhdl:105:17 */
  assign n1226 = snap[113]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1228 = n1225 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1229 = n1226 ? n1228 : n1225;
  /*# pemu_top.vhdl:105:17 */
  assign n1230 = snap[112]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1232 = n1229 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1233 = n1230 ? n1232 : n1229;
  /*# pemu_top.vhdl:105:17 */
  assign n1234 = snap[111]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1236 = n1233 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1237 = n1234 ? n1236 : n1233;
  /*# pemu_top.vhdl:105:17 */
  assign n1238 = snap[110]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1240 = n1237 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1241 = n1238 ? n1240 : n1237;
  /*# pemu_top.vhdl:105:17 */
  assign n1242 = snap[109]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1244 = n1241 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1245 = n1242 ? n1244 : n1241;
  /*# pemu_top.vhdl:105:17 */
  assign n1246 = snap[108]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1248 = n1245 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1249 = n1246 ? n1248 : n1245;
  /*# pemu_top.vhdl:105:17 */
  assign n1250 = snap[107]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1252 = n1249 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1253 = n1250 ? n1252 : n1249;
  /*# pemu_top.vhdl:105:17 */
  assign n1254 = snap[106]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1256 = n1253 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1257 = n1254 ? n1256 : n1253;
  /*# pemu_top.vhdl:105:17 */
  assign n1258 = snap[105]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1260 = n1257 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1261 = n1258 ? n1260 : n1257;
  /*# pemu_top.vhdl:105:17 */
  assign n1262 = snap[104]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1264 = n1261 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1265 = n1262 ? n1264 : n1261;
  /*# pemu_top.vhdl:105:17 */
  assign n1266 = snap[103]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1268 = n1265 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1269 = n1266 ? n1268 : n1265;
  /*# pemu_top.vhdl:105:17 */
  assign n1270 = snap[102]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1272 = n1269 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1273 = n1270 ? n1272 : n1269;
  /*# pemu_top.vhdl:105:17 */
  assign n1274 = snap[101]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1276 = n1273 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1277 = n1274 ? n1276 : n1273;
  /*# pemu_top.vhdl:105:17 */
  assign n1278 = snap[100]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1280 = n1277 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1281 = n1278 ? n1280 : n1277;
  /*# pemu_top.vhdl:105:17 */
  assign n1282 = snap[99]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1284 = n1281 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1285 = n1282 ? n1284 : n1281;
  /*# pemu_top.vhdl:105:17 */
  assign n1286 = snap[98]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1288 = n1285 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1289 = n1286 ? n1288 : n1285;
  /*# pemu_top.vhdl:105:17 */
  assign n1290 = snap[97]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1292 = n1289 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1293 = n1290 ? n1292 : n1289;
  /*# pemu_top.vhdl:105:17 */
  assign n1294 = snap[96]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1296 = n1293 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1297 = n1294 ? n1296 : n1293;
  /*# pemu_top.vhdl:105:17 */
  assign n1305 = snap[143]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n1308 = n1305 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n1310 = snap[142]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1312 = n1308 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1313 = n1310 ? n1312 : n1308;
  /*# pemu_top.vhdl:105:17 */
  assign n1314 = snap[141]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1316 = n1313 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1317 = n1314 ? n1316 : n1313;
  /*# pemu_top.vhdl:105:17 */
  assign n1318 = snap[140]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1320 = n1317 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1321 = n1318 ? n1320 : n1317;
  /*# pemu_top.vhdl:105:17 */
  assign n1322 = snap[139]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1324 = n1321 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1325 = n1322 ? n1324 : n1321;
  /*# pemu_top.vhdl:105:17 */
  assign n1326 = snap[138]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1328 = n1325 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1329 = n1326 ? n1328 : n1325;
  /*# pemu_top.vhdl:105:17 */
  assign n1330 = snap[137]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1332 = n1329 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1333 = n1330 ? n1332 : n1329;
  /*# pemu_top.vhdl:105:17 */
  assign n1334 = snap[136]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1336 = n1333 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1337 = n1334 ? n1336 : n1333;
  /*# pemu_top.vhdl:105:17 */
  assign n1338 = snap[135]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1340 = n1337 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1341 = n1338 ? n1340 : n1337;
  /*# pemu_top.vhdl:105:17 */
  assign n1342 = snap[134]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1344 = n1341 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1345 = n1342 ? n1344 : n1341;
  /*# pemu_top.vhdl:105:17 */
  assign n1346 = snap[133]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1348 = n1345 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1349 = n1346 ? n1348 : n1345;
  /*# pemu_top.vhdl:105:17 */
  assign n1350 = snap[132]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1352 = n1349 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1353 = n1350 ? n1352 : n1349;
  /*# pemu_top.vhdl:105:17 */
  assign n1354 = snap[131]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1356 = n1353 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1357 = n1354 ? n1356 : n1353;
  /*# pemu_top.vhdl:105:17 */
  assign n1358 = snap[130]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1360 = n1357 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1361 = n1358 ? n1360 : n1357;
  /*# pemu_top.vhdl:105:17 */
  assign n1362 = snap[129]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1364 = n1361 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1365 = n1362 ? n1364 : n1361;
  /*# pemu_top.vhdl:105:17 */
  assign n1366 = snap[128]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1368 = n1365 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1369 = n1366 ? n1368 : n1365;
  /*# pemu_top.vhdl:105:17 */
  assign n1370 = snap[127]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1372 = n1369 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1373 = n1370 ? n1372 : n1369;
  /*# pemu_top.vhdl:105:17 */
  assign n1374 = snap[126]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1376 = n1373 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1377 = n1374 ? n1376 : n1373;
  /*# pemu_top.vhdl:105:17 */
  assign n1378 = snap[125]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1380 = n1377 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1381 = n1378 ? n1380 : n1377;
  /*# pemu_top.vhdl:105:17 */
  assign n1382 = snap[124]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1384 = n1381 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1385 = n1382 ? n1384 : n1381;
  /*# pemu_top.vhdl:105:17 */
  assign n1386 = snap[123]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1388 = n1385 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1389 = n1386 ? n1388 : n1385;
  /*# pemu_top.vhdl:105:17 */
  assign n1390 = snap[122]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1392 = n1389 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1393 = n1390 ? n1392 : n1389;
  /*# pemu_top.vhdl:105:17 */
  assign n1394 = snap[121]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1396 = n1393 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1397 = n1394 ? n1396 : n1393;
  /*# pemu_top.vhdl:105:17 */
  assign n1398 = snap[120]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1400 = n1397 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1401 = n1398 ? n1400 : n1397;
  /*# pemu_top.vhdl:105:17 */
  assign n1409 = snap[167]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n1412 = n1409 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n1414 = snap[166]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1416 = n1412 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1417 = n1414 ? n1416 : n1412;
  /*# pemu_top.vhdl:105:17 */
  assign n1418 = snap[165]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1420 = n1417 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1421 = n1418 ? n1420 : n1417;
  /*# pemu_top.vhdl:105:17 */
  assign n1422 = snap[164]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1424 = n1421 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1425 = n1422 ? n1424 : n1421;
  /*# pemu_top.vhdl:105:17 */
  assign n1426 = snap[163]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1428 = n1425 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1429 = n1426 ? n1428 : n1425;
  /*# pemu_top.vhdl:105:17 */
  assign n1430 = snap[162]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1432 = n1429 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1433 = n1430 ? n1432 : n1429;
  /*# pemu_top.vhdl:105:17 */
  assign n1434 = snap[161]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1436 = n1433 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1437 = n1434 ? n1436 : n1433;
  /*# pemu_top.vhdl:105:17 */
  assign n1438 = snap[160]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1440 = n1437 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1441 = n1438 ? n1440 : n1437;
  /*# pemu_top.vhdl:105:17 */
  assign n1442 = snap[159]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1444 = n1441 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1445 = n1442 ? n1444 : n1441;
  /*# pemu_top.vhdl:105:17 */
  assign n1446 = snap[158]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1448 = n1445 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1449 = n1446 ? n1448 : n1445;
  /*# pemu_top.vhdl:105:17 */
  assign n1450 = snap[157]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1452 = n1449 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1453 = n1450 ? n1452 : n1449;
  /*# pemu_top.vhdl:105:17 */
  assign n1454 = snap[156]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1456 = n1453 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1457 = n1454 ? n1456 : n1453;
  /*# pemu_top.vhdl:105:17 */
  assign n1458 = snap[155]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1460 = n1457 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1461 = n1458 ? n1460 : n1457;
  /*# pemu_top.vhdl:105:17 */
  assign n1462 = snap[154]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1464 = n1461 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1465 = n1462 ? n1464 : n1461;
  /*# pemu_top.vhdl:105:17 */
  assign n1466 = snap[153]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1468 = n1465 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1469 = n1466 ? n1468 : n1465;
  /*# pemu_top.vhdl:105:17 */
  assign n1470 = snap[152]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1472 = n1469 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1473 = n1470 ? n1472 : n1469;
  /*# pemu_top.vhdl:105:17 */
  assign n1474 = snap[151]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1476 = n1473 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1477 = n1474 ? n1476 : n1473;
  /*# pemu_top.vhdl:105:17 */
  assign n1478 = snap[150]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1480 = n1477 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1481 = n1478 ? n1480 : n1477;
  /*# pemu_top.vhdl:105:17 */
  assign n1482 = snap[149]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1484 = n1481 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1485 = n1482 ? n1484 : n1481;
  /*# pemu_top.vhdl:105:17 */
  assign n1486 = snap[148]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1488 = n1485 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1489 = n1486 ? n1488 : n1485;
  /*# pemu_top.vhdl:105:17 */
  assign n1490 = snap[147]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1492 = n1489 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1493 = n1490 ? n1492 : n1489;
  /*# pemu_top.vhdl:105:17 */
  assign n1494 = snap[146]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1496 = n1493 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1497 = n1494 ? n1496 : n1493;
  /*# pemu_top.vhdl:105:17 */
  assign n1498 = snap[145]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1500 = n1497 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1501 = n1498 ? n1500 : n1497;
  /*# pemu_top.vhdl:105:17 */
  assign n1502 = snap[144]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1504 = n1501 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1505 = n1502 ? n1504 : n1501;
  /*# pemu_top.vhdl:105:17 */
  assign n1513 = snap[191]; // extract
  /*# pemu_top.vhdl:105:13 */
  assign n1516 = n1513 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:105:17 */
  assign n1518 = snap[190]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1520 = n1516 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1521 = n1518 ? n1520 : n1516;
  /*# pemu_top.vhdl:105:17 */
  assign n1522 = snap[189]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1524 = n1521 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1525 = n1522 ? n1524 : n1521;
  /*# pemu_top.vhdl:105:17 */
  assign n1526 = snap[188]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1528 = n1525 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1529 = n1526 ? n1528 : n1525;
  /*# pemu_top.vhdl:105:17 */
  assign n1530 = snap[187]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1532 = n1529 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1533 = n1530 ? n1532 : n1529;
  /*# pemu_top.vhdl:105:17 */
  assign n1534 = snap[186]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1536 = n1533 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1537 = n1534 ? n1536 : n1533;
  /*# pemu_top.vhdl:105:17 */
  assign n1538 = snap[185]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1540 = n1537 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1541 = n1538 ? n1540 : n1537;
  /*# pemu_top.vhdl:105:17 */
  assign n1542 = snap[184]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1544 = n1541 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1545 = n1542 ? n1544 : n1541;
  /*# pemu_top.vhdl:105:17 */
  assign n1546 = snap[183]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1548 = n1545 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1549 = n1546 ? n1548 : n1545;
  /*# pemu_top.vhdl:105:17 */
  assign n1550 = snap[182]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1552 = n1549 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1553 = n1550 ? n1552 : n1549;
  /*# pemu_top.vhdl:105:17 */
  assign n1554 = snap[181]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1556 = n1553 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1557 = n1554 ? n1556 : n1553;
  /*# pemu_top.vhdl:105:17 */
  assign n1558 = snap[180]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1560 = n1557 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1561 = n1558 ? n1560 : n1557;
  /*# pemu_top.vhdl:105:17 */
  assign n1562 = snap[179]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1564 = n1561 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1565 = n1562 ? n1564 : n1561;
  /*# pemu_top.vhdl:105:17 */
  assign n1566 = snap[178]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1568 = n1565 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1569 = n1566 ? n1568 : n1565;
  /*# pemu_top.vhdl:105:17 */
  assign n1570 = snap[177]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1572 = n1569 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1573 = n1570 ? n1572 : n1569;
  /*# pemu_top.vhdl:105:17 */
  assign n1574 = snap[176]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1576 = n1573 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1577 = n1574 ? n1576 : n1573;
  /*# pemu_top.vhdl:105:17 */
  assign n1578 = snap[175]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1580 = n1577 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1581 = n1578 ? n1580 : n1577;
  /*# pemu_top.vhdl:105:17 */
  assign n1582 = snap[174]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1584 = n1581 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1585 = n1582 ? n1584 : n1581;
  /*# pemu_top.vhdl:105:17 */
  assign n1586 = snap[173]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1588 = n1585 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1589 = n1586 ? n1588 : n1585;
  /*# pemu_top.vhdl:105:17 */
  assign n1590 = snap[172]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1592 = n1589 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1593 = n1590 ? n1592 : n1589;
  /*# pemu_top.vhdl:105:17 */
  assign n1594 = snap[171]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1596 = n1593 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1597 = n1594 ? n1596 : n1593;
  /*# pemu_top.vhdl:105:17 */
  assign n1598 = snap[170]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1600 = n1597 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1601 = n1598 ? n1600 : n1597;
  /*# pemu_top.vhdl:105:17 */
  assign n1602 = snap[169]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1604 = n1601 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1605 = n1602 ? n1604 : n1601;
  /*# pemu_top.vhdl:105:17 */
  assign n1606 = snap[168]; // extract
  /*# pemu_top.vhdl:106:24 */
  assign n1608 = n1605 + 5'b00001;
  /*# pemu_top.vhdl:105:13 */
  assign n1609 = n1606 ? n1608 : n1605;
  /*# pemu_top.vhdl:313:13 */
  assign n1611 = armed ? 1'b0 : armed;
  /*# pemu_top.vhdl:313:13 */
  assign n1614 = armed ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:313:13 */
  assign n1615 = {n881, n985, n1089, n1193, n1297, n1401, n1505, n1609};
  /*# pemu_top.vhdl:313:13 */
  assign n1616 = armed ? n1615 : grp;
  /*# pemu_top.vhdl:311:13 */
  assign n1618 = n777 ? 1'b1 : n1611;
  /*# pemu_top.vhdl:311:13 */
  assign n1620 = n777 ? 1'b0 : n1614;
  /*# pemu_top.vhdl:311:13 */
  assign n1622 = n777 ? grp : n1616;
  /*# pemu_top.vhdl:321:35 */
  assign n1623 = grp[39:35]; // extract
  /*# pemu_top.vhdl:321:25 */
  assign n1624 = {11'b0, n1623};  // uext
  /*# pemu_top.vhdl:321:49 */
  assign n1625 = grp[34:30]; // extract
  /*# pemu_top.vhdl:321:44 */
  assign n1626 = {11'b0, n1625};  // uext
  /*# pemu_top.vhdl:321:44 */
  assign n1627 = n1624 + n1626;
  /*# pemu_top.vhdl:321:58 */
  assign n1628 = grp[29:25]; // extract
  /*# pemu_top.vhdl:321:53 */
  assign n1629 = {11'b0, n1628};  // uext
  /*# pemu_top.vhdl:321:53 */
  assign n1630 = n1627 + n1629;
  /*# pemu_top.vhdl:321:67 */
  assign n1631 = grp[24:20]; // extract
  /*# pemu_top.vhdl:321:62 */
  assign n1632 = {11'b0, n1631};  // uext
  /*# pemu_top.vhdl:321:62 */
  assign n1633 = n1630 + n1632;
  /*# pemu_top.vhdl:322:28 */
  assign n1634 = grp[19:15]; // extract
  /*# pemu_top.vhdl:322:23 */
  assign n1635 = {11'b0, n1634};  // uext
  /*# pemu_top.vhdl:322:23 */
  assign n1636 = n1633 + n1635;
  /*# pemu_top.vhdl:322:37 */
  assign n1637 = grp[14:10]; // extract
  /*# pemu_top.vhdl:322:32 */
  assign n1638 = {11'b0, n1637};  // uext
  /*# pemu_top.vhdl:322:32 */
  assign n1639 = n1636 + n1638;
  /*# pemu_top.vhdl:322:46 */
  assign n1640 = grp[9:5]; // extract
  /*# pemu_top.vhdl:322:41 */
  assign n1641 = {11'b0, n1640};  // uext
  /*# pemu_top.vhdl:322:41 */
  assign n1642 = n1639 + n1641;
  /*# pemu_top.vhdl:322:55 */
  assign n1643 = grp[4:0]; // extract
  /*# pemu_top.vhdl:322:50 */
  assign n1644 = {11'b0, n1643};  // uext
  /*# pemu_top.vhdl:322:50 */
  assign n1645 = n1642 + n1644;
  /*# pemu_top.vhdl:323:30 */
  assign n1647 = hits + 16'b0000000000000001;
  /*# pemu_top.vhdl:329:57 */
  assign n1650 = addr[7:6]; // extract
  /*# pemu_top.vhdl:329:42 */
  assign n1653 = 2'b11 - n1650;
  /*# pemu_top.vhdl:328:17 */
  assign n1657 = prog_sel ? n2806 : 16'b0000000000000000;
  /*# pemu_top.vhdl:331:22 */
  assign n1659 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:332:21 */
  assign n1661 = n1659 == 31'b0000000000000001000000000000000;
  /*# pemu_top.vhdl:333:21 */
  assign n1663 = n1659 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:334:21 */
  assign n1665 = n1659 == 31'b0000000000000001000000000000010;
  /*# pemu_top.vhdl:335:21 */
  assign n1667 = n1659 == 31'b0000000000000001000000000000011;
  /*# pemu_top.vhdl:336:73 */
  assign n1668 = pin_out[15:0]; // extract
  /*# pemu_top.vhdl:336:21 */
  assign n1670 = n1659 == 31'b0000000000000001000000000010000;
  /*# pemu_top.vhdl:337:92 */
  assign n1671 = pin_out[17:16]; // extract
  /*# pemu_top.vhdl:337:66 */
  assign n1673 = {14'b00000000000000, n1671};
  /*# pemu_top.vhdl:337:21 */
  assign n1675 = n1659 == 31'b0000000000000001000000000010001;
  /*# pemu_top.vhdl:338:73 */
  assign n1676 = pin_dir[15:0]; // extract
  /*# pemu_top.vhdl:338:21 */
  assign n1678 = n1659 == 31'b0000000000000001000000000010010;
  /*# pemu_top.vhdl:339:92 */
  assign n1679 = pin_dir[17:16]; // extract
  /*# pemu_top.vhdl:339:66 */
  assign n1681 = {14'b00000000000000, n1679};
  /*# pemu_top.vhdl:339:21 */
  assign n1683 = n1659 == 31'b0000000000000001000000000010011;
  /*# pemu_top.vhdl:340:56 */
  assign n1685 = {12'b000000000000, enable};
  /*# pemu_top.vhdl:340:21 */
  assign n1687 = n1659 == 31'b0000000000000001000000000010110;
  /*# pemu_top.vhdl:331:17 */
  assign n1688 = {n1687, n1683, n1678, n1675, n1670, n1667, n1665, n1663, n1661};
  /*# pemu_top.vhdl:331:17 */
  always @*
    case (n1688)
      9'b100000000: n1690 = n1685;
      9'b010000000: n1690 = n1681;
      9'b001000000: n1690 = n1676;
      9'b000100000: n1690 = n1673;
      9'b000010000: n1690 = n1668;
      9'b000001000: n1690 = hits;
      9'b000000100: n1690 = code;
      9'b000000010: n1690 = scratch;
      9'b000000001: n1690 = 16'b1100000100001100;
      default: n1690 = n1657;
    endcase
  /*# pemu_top.vhdl:115:13 */
  assign n1696 = addr[15:8]; // extract
  /*# pemu_top.vhdl:115:27 */
  assign n1698 = n1696 == 8'b10000001;
  /*# pemu_top.vhdl:115:40 */
  assign n1699 = addr[7]; // extract
  /*# pemu_top.vhdl:115:44 */
  assign n1700 = ~n1699;
  /*# pemu_top.vhdl:115:35 */
  assign n1701 = n1700 & n1698;
  /*# pemu_top.vhdl:116:32 */
  assign n1702 = addr[6:5]; // extract
  /*# pemu_top.vhdl:116:20 */
  assign n1703 = {29'b0, n1702};  // uext
  /*# pemu_top.vhdl:116:13 */
  assign n1704 = {1'b0, n1703};  // uext
  /*# pemu_top.vhdl:115:9 */
  assign n1707 = n1701 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:115:9 */
  assign n1713 = n1701 ? n1704 : 32'bX;
  /*# pemu_top.vhdl:118:9 */
  assign n1719 = n1707 ? 32'b11111111111111111111111111111111 : n1713;
  /*# pemu_top.vhdl:344:22 */
  assign n1721 = $signed(n1719) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:345:41 */
  assign n1722 = addr[4:0]; // extract
  /*# pemu_top.vhdl:345:26 */
  assign n1723 = {26'b0, n1722};  // uext
  /*# pemu_top.vhdl:347:64 */
  assign n1724 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:347:64 */
  assign n1726 = 2'b11 - n1724;
  /*# pemu_top.vhdl:347:68 */
  assign n1730 = {n2807, 9'b000000000};
  /*# pemu_top.vhdl:347:91 */
  assign n1731 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:347:82 */
  assign n1734 = {n1730, n2808};
  /*# pemu_top.vhdl:346:25 */
  assign n1736 = n1723 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:349:68 */
  assign n1737 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:349:68 */
  assign n1739 = 2'b11 - n1737;
  /*# pemu_top.vhdl:350:37 */
  assign n1742 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:350:37 */
  assign n1744 = 2'b11 - n1742;
  /*# pemu_top.vhdl:350:68 */
  assign n1746 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:350:68 */
  assign n1748 = 2'b11 - n1746;
  /*# pemu_top.vhdl:348:25 */
  assign n1753 = n1723 == 31'b0000000000000000000000000001010;
  /*# pemu_top.vhdl:351:55 */
  assign n1754 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:351:55 */
  assign n1756 = 2'b11 - n1754;
  /*# pemu_top.vhdl:351:25 */
  assign n1760 = n1723 == 31'b0000000000000000000000000001011;
  /*# pemu_top.vhdl:353:64 */
  assign n1761 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:353:64 */
  assign n1763 = 2'b11 - n1761;
  /*# pemu_top.vhdl:353:68 */
  assign n1767 = {n2834, 1'b0};
  /*# pemu_top.vhdl:353:82 */
  assign n1768 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:353:74 */
  assign n1771 = {n1767, n2835};
  /*# pemu_top.vhdl:354:38 */
  assign n1773 = {n1771, 1'b0};
  /*# pemu_top.vhdl:354:70 */
  assign n1774 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:354:70 */
  assign n1776 = 2'b11 - n1774;
  /*# pemu_top.vhdl:354:44 */
  assign n1779 = {n1773, n2836};
  /*# pemu_top.vhdl:354:74 */
  assign n1781 = {n1779, 1'b0};
  /*# pemu_top.vhdl:355:64 */
  assign n1782 = n1719[1:0];  // trunc
  /*# pemu_top.vhdl:355:64 */
  assign n1784 = 2'b11 - n1782;
  /*# pemu_top.vhdl:355:38 */
  assign n1787 = {n1781, n2837};
  /*# pemu_top.vhdl:352:25 */
  assign n1789 = n1723 == 31'b0000000000000000000000000001100;
  /*# pemu_top.vhdl:345:21 */
  assign n1790 = {n1789, n1760, n1753, n1736};
  /*# pemu_top.vhdl:345:21 */
  always @*
    case (n1790)
      4'b1000: n1791 = n1787;
      4'b0100: n1791 = n2833;
      4'b0010: n1791 = n2810;
      4'b0001: n1791 = n1734;
      default: n1791 = n1690;
    endcase
  /*# pemu_top.vhdl:345:21 */
  always @*
    case (n1790)
      4'b1000: n1792 = rx_hold;
      4'b0100: n1792 = rx_hold;
      4'b0010: n1792 = n2832;
      4'b0001: n1792 = rx_hold;
      default: n1792 = rx_hold;
    endcase
  /*# pemu_top.vhdl:344:17 */
  assign n1793 = n1721 ? n1791 : n1690;
  /*# pemu_top.vhdl:326:13 */
  assign n1796 = n1721 & re;
  /*# pemu_top.vhdl:227:9 */
  assign n1802 = {14'b00000000000000, n759};
  /*# pemu_top.vhdl:365:5 */
  tdc_line #(
    .N(192))
    u_tdc (
    .clk(clk),
    .din(n1867),
    .snap(snap));
  /*# pemu_top.vhdl:367:43 */
  assign n1867 = ui_in[3]; // extract
  /*# pemu_top.vhdl:376:22 */
  assign n1871 = rx_lvl[11:9]; // extract
  /*# pemu_top.vhdl:376:26 */
  assign n1872 = {28'b0, n1871};  // uext
  /*# pemu_top.vhdl:376:26 */
  assign n1874 = n1872 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:376:13 */
  assign n1877 = n1874 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:376:22 */
  assign n1879 = rx_lvl[8:6]; // extract
  /*# pemu_top.vhdl:376:26 */
  assign n1880 = {28'b0, n1879};  // uext
  /*# pemu_top.vhdl:376:26 */
  assign n1882 = n1880 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:376:13 */
  assign n1884 = n1882 ? 1'b1 : n1877;
  /*# pemu_top.vhdl:376:22 */
  assign n1885 = rx_lvl[5:3]; // extract
  /*# pemu_top.vhdl:376:26 */
  assign n1886 = {28'b0, n1885};  // uext
  /*# pemu_top.vhdl:376:26 */
  assign n1888 = n1886 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:376:13 */
  assign n1890 = n1888 ? 1'b1 : n1884;
  /*# pemu_top.vhdl:376:22 */
  assign n1891 = rx_lvl[2:0]; // extract
  /*# pemu_top.vhdl:376:26 */
  assign n1892 = {28'b0, n1891};  // uext
  /*# pemu_top.vhdl:376:26 */
  assign n1894 = n1892 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:376:13 */
  assign n1896 = n1894 ? 1'b1 : n1890;
  /*# pemu_top.vhdl:382:51 */
  assign n1899 = pin_out[9:4]; // extract
  /*# pemu_top.vhdl:384:38 */
  assign n1901 = pin_od[10]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1902 = n1901 ? 1'b0 : n1903;
  /*# pemu_top.vhdl:384:65 */
  assign n1903 = pin_out[10]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1904 = pin_dir[10]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1905 = pin_od[10]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1906 = ~n1905;
  /*# pemu_top.vhdl:385:77 */
  assign n1907 = pin_out[10]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1908 = ~n1907;
  /*# pemu_top.vhdl:385:63 */
  assign n1909 = n1906 | n1908;
  /*# pemu_top.vhdl:385:39 */
  assign n1910 = n1904 & n1909;
  /*# pemu_top.vhdl:384:38 */
  assign n1912 = pin_od[11]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1913 = n1912 ? 1'b0 : n1914;
  /*# pemu_top.vhdl:384:65 */
  assign n1914 = pin_out[11]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1915 = pin_dir[11]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1916 = pin_od[11]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1917 = ~n1916;
  /*# pemu_top.vhdl:385:77 */
  assign n1918 = pin_out[11]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1919 = ~n1918;
  /*# pemu_top.vhdl:385:63 */
  assign n1920 = n1917 | n1919;
  /*# pemu_top.vhdl:385:39 */
  assign n1921 = n1915 & n1920;
  /*# pemu_top.vhdl:384:38 */
  assign n1923 = pin_od[12]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1924 = n1923 ? 1'b0 : n1925;
  /*# pemu_top.vhdl:384:65 */
  assign n1925 = pin_out[12]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1926 = pin_dir[12]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1927 = pin_od[12]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1928 = ~n1927;
  /*# pemu_top.vhdl:385:77 */
  assign n1929 = pin_out[12]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1930 = ~n1929;
  /*# pemu_top.vhdl:385:63 */
  assign n1931 = n1928 | n1930;
  /*# pemu_top.vhdl:385:39 */
  assign n1932 = n1926 & n1931;
  /*# pemu_top.vhdl:384:38 */
  assign n1934 = pin_od[13]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1935 = n1934 ? 1'b0 : n1936;
  /*# pemu_top.vhdl:384:65 */
  assign n1936 = pin_out[13]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1937 = pin_dir[13]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1938 = pin_od[13]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1939 = ~n1938;
  /*# pemu_top.vhdl:385:77 */
  assign n1940 = pin_out[13]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1941 = ~n1940;
  /*# pemu_top.vhdl:385:63 */
  assign n1942 = n1939 | n1941;
  /*# pemu_top.vhdl:385:39 */
  assign n1943 = n1937 & n1942;
  /*# pemu_top.vhdl:384:38 */
  assign n1945 = pin_od[14]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1946 = n1945 ? 1'b0 : n1947;
  /*# pemu_top.vhdl:384:65 */
  assign n1947 = pin_out[14]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1948 = pin_dir[14]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1949 = pin_od[14]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1950 = ~n1949;
  /*# pemu_top.vhdl:385:77 */
  assign n1951 = pin_out[14]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1952 = ~n1951;
  /*# pemu_top.vhdl:385:63 */
  assign n1953 = n1950 | n1952;
  /*# pemu_top.vhdl:385:39 */
  assign n1954 = n1948 & n1953;
  /*# pemu_top.vhdl:384:38 */
  assign n1956 = pin_od[15]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1957 = n1956 ? 1'b0 : n1958;
  /*# pemu_top.vhdl:384:65 */
  assign n1958 = pin_out[15]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1959 = pin_dir[15]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1960 = pin_od[15]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1961 = ~n1960;
  /*# pemu_top.vhdl:385:77 */
  assign n1962 = pin_out[15]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1963 = ~n1962;
  /*# pemu_top.vhdl:385:63 */
  assign n1964 = n1961 | n1963;
  /*# pemu_top.vhdl:385:39 */
  assign n1965 = n1959 & n1964;
  /*# pemu_top.vhdl:384:38 */
  assign n1967 = pin_od[16]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1968 = n1967 ? 1'b0 : n1969;
  /*# pemu_top.vhdl:384:65 */
  assign n1969 = pin_out[16]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1970 = pin_dir[16]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1971 = pin_od[16]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1972 = ~n1971;
  /*# pemu_top.vhdl:385:77 */
  assign n1973 = pin_out[16]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1974 = ~n1973;
  /*# pemu_top.vhdl:385:63 */
  assign n1975 = n1972 | n1974;
  /*# pemu_top.vhdl:385:39 */
  assign n1976 = n1970 & n1975;
  /*# pemu_top.vhdl:384:38 */
  assign n1978 = pin_od[17]; // extract
  /*# pemu_top.vhdl:384:27 */
  assign n1979 = n1978 ? 1'b0 : n1980;
  /*# pemu_top.vhdl:384:65 */
  assign n1980 = pin_out[17]; // extract
  /*# pemu_top.vhdl:385:30 */
  assign n1981 = pin_dir[17]; // extract
  /*# pemu_top.vhdl:385:54 */
  assign n1982 = pin_od[17]; // extract
  /*# pemu_top.vhdl:385:44 */
  assign n1983 = ~n1982;
  /*# pemu_top.vhdl:385:77 */
  assign n1984 = pin_out[17]; // extract
  /*# pemu_top.vhdl:385:66 */
  assign n1985 = ~n1984;
  /*# pemu_top.vhdl:385:63 */
  assign n1986 = n1983 | n1985;
  /*# pemu_top.vhdl:385:39 */
  assign n1987 = n1981 & n1986;
  /*# pemu_top.vhdl:65:12 */
  assign n1988 = {\eng_g[0]_u_eng.pc_out , \eng_g[1]_u_eng.pc_out , \eng_g[2]_u_eng.pc_out , \eng_g[3]_u_eng.pc_out };
  /*# pemu_top.vhdl:67:12 */
  assign n1989 = {n39, n53, n67, n81};
  /*# pemu_top.vhdl:68:12 */
  assign n1990 = {n83, n69, n55, n41};
  /*# pemu_top.vhdl:82:12 */
  assign n1991 = {\eng_g[0]_u_eng.out_mask , \eng_g[1]_u_eng.out_mask , \eng_g[2]_u_eng.out_mask , \eng_g[3]_u_eng.out_mask };
  /*# pemu_top.vhdl:82:16 */
  assign n1992 = {\eng_g[0]_u_eng.out_val , \eng_g[1]_u_eng.out_val , \eng_g[2]_u_eng.out_val , \eng_g[3]_u_eng.out_val };
  /*# pemu_top.vhdl:82:20 */
  assign n1993 = {\eng_g[0]_u_eng.dir_mask , \eng_g[1]_u_eng.dir_mask , \eng_g[2]_u_eng.dir_mask , \eng_g[3]_u_eng.dir_mask };
  /*# pemu_top.vhdl:82:24 */
  assign n1994 = {\eng_g[0]_u_eng.dir_val , \eng_g[1]_u_eng.dir_val , \eng_g[2]_u_eng.dir_val , \eng_g[3]_u_eng.dir_val };
  /*# pemu_top.vhdl:84:12 */
  assign n1995 = {\eng_g[0]_u_eng.irq_set , \eng_g[1]_u_eng.irq_set , \eng_g[2]_u_eng.irq_set , \eng_g[3]_u_eng.irq_set };
  /*# pemu_top.vhdl:84:18 */
  assign n1996 = {\eng_g[0]_u_eng.irq_clr , \eng_g[1]_u_eng.irq_clr , \eng_g[2]_u_eng.irq_clr , \eng_g[3]_u_eng.irq_clr };
  /*# pemu_top.vhdl:88:12 */
  assign n1997 = {\eng_g[0]_u_eng.rx_data , \eng_g[1]_u_eng.rx_data , \eng_g[2]_u_eng.rx_data , \eng_g[3]_u_eng.rx_data };
  /*# pemu_top.vhdl:90:12 */
  assign n1998 = {\eng_g[0]_u_eng.tx_level , \eng_g[1]_u_eng.tx_level , \eng_g[2]_u_eng.tx_level , \eng_g[3]_u_eng.tx_level };
  /*# pemu_top.vhdl:90:20 */
  assign n1999 = {\eng_g[0]_u_eng.rx_level , \eng_g[1]_u_eng.rx_level , \eng_g[2]_u_eng.rx_level , \eng_g[3]_u_eng.rx_level };
  /*# pemu_top.vhdl:91:12 */
  assign n2000 = {\eng_g[0]_u_eng.pc_dbg , \eng_g[1]_u_eng.pc_dbg , \eng_g[2]_u_eng.pc_dbg , \eng_g[3]_u_eng.pc_dbg };
  /*# pemu_top.vhdl:92:12 */
  assign n2001 = {\eng_g[3]_u_eng.f_dbg , \eng_g[2]_u_eng.f_dbg , \eng_g[1]_u_eng.f_dbg , \eng_g[0]_u_eng.f_dbg };
  /*# pemu_top.vhdl:35:9 */
  assign n2002 = {n1899, n1896, miso};
  /*# pemu_top.vhdl:37:9 */
  assign n2003 = {n1979, n1968, n1957, n1946, n1935, n1924, n1913, n1902};
  /*# pemu_top.vhdl:38:9 */
  assign n2004 = {n1987, n1976, n1965, n1954, n1943, n1932, n1921, n1910};
  /*# pemu_top.vhdl:61:12 */
  assign n2005 = ~n381;
  /*# pemu_top.vhdl:61:12 */
  assign n2006 = re & n2005;
  /*# pemu_top.vhdl:227:9 */
  assign n2007 = n2006 ? n1793 : reg_dat;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk)
    n2008 <= n2007;
  /*# pemu_top.vhdl:227:9 */
  assign n2009 = we ? n483 : scratch;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2010 <= 16'b0000000000000000;
    else
      n2010 <= n2009;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2011 <= 32'b00000000000000000000000000000000;
    else
      n2011 <= n773;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2012 <= 32'b00000000000000000000000000000000;
    else
      n2012 <= n774;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2013 <= 32'b00000000000000000000000000000000;
    else
      n2013 <= n1802;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2014 <= 32'b00000000000000000000000000000000;
    else
      n2014 <= pad;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2015 <= 32'b00000000000000000000000000000000;
    else
      n2015 <= s1;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2016 <= 32'b00000000000000000000000000000000;
    else
      n2016 <= s2;
  /*# pemu_top.vhdl:126:9 */
  always @(posedge clk or posedge n4)
    if (n4)
      n2017 <= 2'b00;
    else
      n2017 <= n8;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2018 <= 48'b000000000000000000000000000000000000000000000000;
    else
      n2018 <= n384;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2019 <= 8'b00000000;
    else
      n2019 <= n460;
  /*# pemu_top.vhdl:227:9 */
  assign n2020 = n760 ? n748 : cfg;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2021 <= 584'b00000000000000000000000000000000000000000000000000000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000010000000000001111101100000100000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000100000100000000000011111011000001000001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000;
    else
      n2021 <= n2020;
  /*# pemu_top.vhdl:227:9 */
  assign n2022 = we ? n753 : enable;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2023 <= 4'b0000;
    else
      n2023 <= n2022;
  /*# pemu_top.vhdl:81:12 */
  assign n2024 = ~n381;
  /*# pemu_top.vhdl:81:12 */
  assign n2025 = n762 & n2024;
  /*# pemu_top.vhdl:227:9 */
  assign n2026 = n2025 ? n750 : start_pc;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk)
    n2027 <= n2026;
  /*# pemu_top.vhdl:86:12 */
  assign n2028 = ~n381;
  /*# pemu_top.vhdl:86:12 */
  assign n2029 = n763 & n2028;
  /*# pemu_top.vhdl:227:9 */
  assign n2030 = n2029 ? n751 : tx_lo;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk)
    n2031 <= n2030;
  /*# pemu_top.vhdl:93:12 */
  assign n2032 = ~n381;
  /*# pemu_top.vhdl:93:12 */
  assign n2033 = n1796 & n2032;
  /*# pemu_top.vhdl:227:9 */
  assign n2034 = n2033 ? n1792 : rx_hold;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk)
    n2035 <= n2034;
  /*# pemu_top.vhdl:227:9 */
  assign n2036 = ev ? n1645 : code;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2037 <= 16'b0000000000000000;
    else
      n2037 <= n2036;
  /*# pemu_top.vhdl:227:9 */
  assign n2038 = ev ? n1647 : hits;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2039 <= 16'b0000000000000000;
    else
      n2039 <= n2038;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2040 <= 1'b0;
    else
      n2040 <= n1618;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk or posedge n381)
    if (n381)
      n2041 <= 1'b0;
    else
      n2041 <= n1620;
  /*# pemu_top.vhdl:99:12 */
  assign n2042 = ~n381;
  /*# pemu_top.vhdl:227:9 */
  assign n2043 = n2042 ? n1622 : grp;
  /*# pemu_top.vhdl:227:9 */
  always @(posedge clk)
    n2044 <= n2043;
  /*# pemu_top.vhdl:185:48 */
  assign n2045 = tx_lo[n292 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:196:17 */
  assign n2046 = n334[1]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2047 = ~n2046;
  /*# pemu_top.vhdl:196:17 */
  assign n2048 = n334[0]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2049 = ~n2048;
  /*# pemu_top.vhdl:196:17 */
  assign n2050 = n2047 & n2049;
  /*# pemu_top.vhdl:196:17 */
  assign n2051 = n2047 & n2048;
  /*# pemu_top.vhdl:196:17 */
  assign n2052 = n2046 & n2049;
  /*# pemu_top.vhdl:196:17 */
  assign n2053 = n2046 & n2048;
  /*# pemu_top.vhdl:196:17 */
  assign n2054 = n336[0]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2055 = n2050 ? 1'b1 : n2054;
  /*# pemu_top.vhdl:196:17 */
  assign n2056 = n336[1]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2057 = n2051 ? 1'b1 : n2056;
  /*# pemu_top.vhdl:196:17 */
  assign n2058 = n336[2]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2059 = n2052 ? 1'b1 : n2058;
  /*# pemu_top.vhdl:196:17 */
  assign n2060 = n336[3]; // extract
  /*# pemu_top.vhdl:196:17 */
  assign n2061 = n2053 ? 1'b1 : n2060;
  /*# pemu_top.vhdl:196:17 */
  assign n2062 = {n2061, n2059, n2057, n2055};
  /*# pemu_top.vhdl:199:17 */
  assign n2063 = n346[1]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2064 = ~n2063;
  /*# pemu_top.vhdl:199:17 */
  assign n2065 = n346[0]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2066 = ~n2065;
  /*# pemu_top.vhdl:199:17 */
  assign n2067 = n2064 & n2066;
  /*# pemu_top.vhdl:199:17 */
  assign n2068 = n2064 & n2065;
  /*# pemu_top.vhdl:199:17 */
  assign n2069 = n2063 & n2066;
  /*# pemu_top.vhdl:199:17 */
  assign n2070 = n2063 & n2065;
  /*# pemu_top.vhdl:199:17 */
  assign n2071 = n348[0]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2072 = n2067 ? 1'b1 : n2071;
  /*# pemu_top.vhdl:199:17 */
  assign n2073 = n348[1]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2074 = n2068 ? 1'b1 : n2073;
  /*# pemu_top.vhdl:199:17 */
  assign n2075 = n348[2]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2076 = n2069 ? 1'b1 : n2075;
  /*# pemu_top.vhdl:199:17 */
  assign n2077 = n348[3]; // extract
  /*# pemu_top.vhdl:199:17 */
  assign n2078 = n2070 ? 1'b1 : n2077;
  /*# pemu_top.vhdl:199:17 */
  assign n2079 = {n2078, n2076, n2074, n2072};
  /*# pemu_top.vhdl:202:17 */
  assign n2080 = n358[1]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2081 = ~n2080;
  /*# pemu_top.vhdl:202:17 */
  assign n2082 = n358[0]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2083 = ~n2082;
  /*# pemu_top.vhdl:202:17 */
  assign n2084 = n2081 & n2083;
  /*# pemu_top.vhdl:202:17 */
  assign n2085 = n2081 & n2082;
  /*# pemu_top.vhdl:202:17 */
  assign n2086 = n2080 & n2083;
  /*# pemu_top.vhdl:202:17 */
  assign n2087 = n2080 & n2082;
  /*# pemu_top.vhdl:202:17 */
  assign n2088 = n361[0]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2089 = n2084 ? n360 : n2088;
  /*# pemu_top.vhdl:202:17 */
  assign n2090 = n361[1]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2091 = n2085 ? n360 : n2090;
  /*# pemu_top.vhdl:202:17 */
  assign n2092 = n361[2]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2093 = n2086 ? n360 : n2092;
  /*# pemu_top.vhdl:202:17 */
  assign n2094 = n361[3]; // extract
  /*# pemu_top.vhdl:202:17 */
  assign n2095 = n2087 ? n360 : n2094;
  /*# pemu_top.vhdl:202:17 */
  assign n2096 = {n2095, n2093, n2091, n2089};
  /*# pemu_top.vhdl:259:29 */
  assign n2097 = n530[1]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2098 = ~n2097;
  /*# pemu_top.vhdl:259:29 */
  assign n2099 = n530[0]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2100 = ~n2099;
  /*# pemu_top.vhdl:259:29 */
  assign n2101 = n2098 & n2100;
  /*# pemu_top.vhdl:259:29 */
  assign n2102 = n2098 & n2099;
  /*# pemu_top.vhdl:259:29 */
  assign n2103 = n2097 & n2100;
  /*# pemu_top.vhdl:259:29 */
  assign n2104 = n2097 & n2099;
  /*# pemu_top.vhdl:259:29 */
  assign n2105 = n488[0]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2106 = n2101 ? n532 : n2105;
  /*# pemu_top.vhdl:259:29 */
  assign n2107 = n488[1]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2108 = n2102 ? n532 : n2107;
  /*# pemu_top.vhdl:259:29 */
  assign n2109 = n488[2]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2110 = n2103 ? n532 : n2109;
  /*# pemu_top.vhdl:259:29 */
  assign n2111 = n488[3]; // extract
  /*# pemu_top.vhdl:259:29 */
  assign n2112 = n2104 ? n532 : n2111;
  /*# pemu_top.vhdl:259:29 */
  assign n2113 = {n2112, n2110, n2108, n2106};
  /*# pemu_top.vhdl:260:29 */
  assign n2114 = n536[1]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2115 = ~n2114;
  /*# pemu_top.vhdl:260:29 */
  assign n2116 = n536[0]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2117 = ~n2116;
  /*# pemu_top.vhdl:260:29 */
  assign n2118 = n2115 & n2117;
  /*# pemu_top.vhdl:260:29 */
  assign n2119 = n2115 & n2116;
  /*# pemu_top.vhdl:260:29 */
  assign n2120 = n2114 & n2117;
  /*# pemu_top.vhdl:260:29 */
  assign n2121 = n2114 & n2116;
  /*# pemu_top.vhdl:260:29 */
  assign n2122 = start_pc[5:0]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2123 = n2118 ? n538 : n2122;
  /*# pemu_top.vhdl:260:29 */
  assign n2124 = start_pc[11:6]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2125 = n2119 ? n538 : n2124;
  /*# pemu_top.vhdl:260:29 */
  assign n2126 = start_pc[17:12]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2127 = n2120 ? n538 : n2126;
  /*# pemu_top.vhdl:260:29 */
  assign n2128 = start_pc[23:18]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n2129 = n2121 ? n538 : n2128;
  /*# pemu_top.vhdl:260:29 */
  assign n2130 = {n2129, n2127, n2125, n2123};
  /*# pemu_top.vhdl:262:29 */
  assign n2131 = n544[1]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2132 = ~n2131;
  /*# pemu_top.vhdl:262:29 */
  assign n2133 = n544[0]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2134 = ~n2133;
  /*# pemu_top.vhdl:262:29 */
  assign n2135 = n2132 & n2134;
  /*# pemu_top.vhdl:262:29 */
  assign n2136 = n2132 & n2133;
  /*# pemu_top.vhdl:262:29 */
  assign n2137 = n2131 & n2134;
  /*# pemu_top.vhdl:262:29 */
  assign n2138 = n2131 & n2133;
  /*# pemu_top.vhdl:262:29 */
  assign n2139 = cfg[4:0]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2140 = n2135 ? n546 : n2139;
  /*# pemu_top.vhdl:262:29 */
  assign n2141 = cfg[145:5]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2142 = cfg[150:146]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2143 = n2136 ? n546 : n2142;
  /*# pemu_top.vhdl:262:29 */
  assign n2144 = cfg[291:151]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2145 = cfg[296:292]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2146 = n2137 ? n546 : n2145;
  /*# pemu_top.vhdl:262:29 */
  assign n2147 = cfg[437:297]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2148 = cfg[442:438]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2149 = n2138 ? n546 : n2148;
  /*# pemu_top.vhdl:262:29 */
  assign n2150 = cfg[583:443]; // extract
  /*# pemu_top.vhdl:262:29 */
  assign n2151 = {n2150, n2149, n2147, n2146, n2144, n2143, n2141, n2140};
  /*# pemu_top.vhdl:263:29 */
  assign n2152 = n550[1]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2153 = ~n2152;
  /*# pemu_top.vhdl:263:29 */
  assign n2154 = n550[0]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2155 = ~n2154;
  /*# pemu_top.vhdl:263:29 */
  assign n2156 = n2153 & n2155;
  /*# pemu_top.vhdl:263:29 */
  assign n2157 = n2153 & n2154;
  /*# pemu_top.vhdl:263:29 */
  assign n2158 = n2152 & n2155;
  /*# pemu_top.vhdl:263:29 */
  assign n2159 = n2152 & n2154;
  /*# pemu_top.vhdl:263:29 */
  assign n2160 = n2151[4:0]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2161 = n2151[9:5]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2162 = n2156 ? n552 : n2161;
  /*# pemu_top.vhdl:263:29 */
  assign n2163 = n2151[150:10]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2164 = n2151[155:151]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2165 = n2157 ? n552 : n2164;
  /*# pemu_top.vhdl:263:29 */
  assign n2166 = n2151[296:156]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2167 = n2151[301:297]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2168 = n2158 ? n552 : n2167;
  /*# pemu_top.vhdl:263:29 */
  assign n2169 = n2151[442:302]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2170 = n2151[447:443]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2171 = n2159 ? n552 : n2170;
  /*# pemu_top.vhdl:263:29 */
  assign n2172 = n2151[583:448]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n2173 = {n2172, n2171, n2169, n2168, n2166, n2165, n2163, n2162, n2160};
  /*# pemu_top.vhdl:264:29 */
  assign n2174 = n556[1]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2175 = ~n2174;
  /*# pemu_top.vhdl:264:29 */
  assign n2176 = n556[0]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2177 = ~n2176;
  /*# pemu_top.vhdl:264:29 */
  assign n2178 = n2175 & n2177;
  /*# pemu_top.vhdl:264:29 */
  assign n2179 = n2175 & n2176;
  /*# pemu_top.vhdl:264:29 */
  assign n2180 = n2174 & n2177;
  /*# pemu_top.vhdl:264:29 */
  assign n2181 = n2174 & n2176;
  /*# pemu_top.vhdl:264:29 */
  assign n2182 = n2173[24:0]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2183 = n2173[30:25]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2184 = n2178 ? n558 : n2183;
  /*# pemu_top.vhdl:264:29 */
  assign n2185 = n2173[170:31]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2186 = n2173[176:171]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2187 = n2179 ? n558 : n2186;
  /*# pemu_top.vhdl:264:29 */
  assign n2188 = n2173[316:177]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2189 = n2173[322:317]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2190 = n2180 ? n558 : n2189;
  /*# pemu_top.vhdl:264:29 */
  assign n2191 = n2173[462:323]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2192 = n2173[468:463]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2193 = n2181 ? n558 : n2192;
  /*# pemu_top.vhdl:264:29 */
  assign n2194 = n2173[583:469]; // extract
  /*# pemu_top.vhdl:264:29 */
  assign n2195 = {n2194, n2193, n2191, n2190, n2188, n2187, n2185, n2184, n2182};
  /*# pemu_top.vhdl:266:29 */
  assign n2196 = n564[1]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2197 = ~n2196;
  /*# pemu_top.vhdl:266:29 */
  assign n2198 = n564[0]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2199 = ~n2198;
  /*# pemu_top.vhdl:266:29 */
  assign n2200 = n2197 & n2199;
  /*# pemu_top.vhdl:266:29 */
  assign n2201 = n2197 & n2198;
  /*# pemu_top.vhdl:266:29 */
  assign n2202 = n2196 & n2199;
  /*# pemu_top.vhdl:266:29 */
  assign n2203 = n2196 & n2198;
  /*# pemu_top.vhdl:266:29 */
  assign n2204 = cfg[9:0]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2205 = cfg[14:10]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2206 = n2200 ? n566 : n2205;
  /*# pemu_top.vhdl:266:29 */
  assign n2207 = cfg[155:15]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2208 = cfg[160:156]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2209 = n2201 ? n566 : n2208;
  /*# pemu_top.vhdl:266:29 */
  assign n2210 = cfg[301:161]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2211 = cfg[306:302]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2212 = n2202 ? n566 : n2211;
  /*# pemu_top.vhdl:266:29 */
  assign n2213 = cfg[447:307]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2214 = cfg[452:448]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2215 = n2203 ? n566 : n2214;
  /*# pemu_top.vhdl:266:29 */
  assign n2216 = cfg[583:453]; // extract
  /*# pemu_top.vhdl:266:29 */
  assign n2217 = {n2216, n2215, n2213, n2212, n2210, n2209, n2207, n2206, n2204};
  /*# pemu_top.vhdl:267:29 */
  assign n2218 = n570[1]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2219 = ~n2218;
  /*# pemu_top.vhdl:267:29 */
  assign n2220 = n570[0]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2221 = ~n2220;
  /*# pemu_top.vhdl:267:29 */
  assign n2222 = n2219 & n2221;
  /*# pemu_top.vhdl:267:29 */
  assign n2223 = n2219 & n2220;
  /*# pemu_top.vhdl:267:29 */
  assign n2224 = n2218 & n2221;
  /*# pemu_top.vhdl:267:29 */
  assign n2225 = n2218 & n2220;
  /*# pemu_top.vhdl:267:29 */
  assign n2226 = n2217[30:0]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2227 = n2217[33:31]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2228 = n2222 ? n572 : n2227;
  /*# pemu_top.vhdl:267:29 */
  assign n2229 = n2217[176:34]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2230 = n2217[179:177]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2231 = n2223 ? n572 : n2230;
  /*# pemu_top.vhdl:267:29 */
  assign n2232 = n2217[322:180]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2233 = n2217[325:323]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2234 = n2224 ? n572 : n2233;
  /*# pemu_top.vhdl:267:29 */
  assign n2235 = n2217[468:326]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2236 = n2217[471:469]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2237 = n2225 ? n572 : n2236;
  /*# pemu_top.vhdl:267:29 */
  assign n2238 = n2217[583:472]; // extract
  /*# pemu_top.vhdl:267:29 */
  assign n2239 = {n2238, n2237, n2235, n2234, n2232, n2231, n2229, n2228, n2226};
  /*# pemu_top.vhdl:268:29 */
  assign n2240 = n576[1]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2241 = ~n2240;
  /*# pemu_top.vhdl:268:29 */
  assign n2242 = n576[0]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2243 = ~n2242;
  /*# pemu_top.vhdl:268:29 */
  assign n2244 = n2241 & n2243;
  /*# pemu_top.vhdl:268:29 */
  assign n2245 = n2241 & n2242;
  /*# pemu_top.vhdl:268:29 */
  assign n2246 = n2240 & n2243;
  /*# pemu_top.vhdl:268:29 */
  assign n2247 = n2240 & n2242;
  /*# pemu_top.vhdl:268:29 */
  assign n2248 = n2239[14:0]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2249 = n2239[19:15]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2250 = n2244 ? n578 : n2249;
  /*# pemu_top.vhdl:268:29 */
  assign n2251 = n2239[160:20]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2252 = n2239[165:161]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2253 = n2245 ? n578 : n2252;
  /*# pemu_top.vhdl:268:29 */
  assign n2254 = n2239[306:166]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2255 = n2239[311:307]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2256 = n2246 ? n578 : n2255;
  /*# pemu_top.vhdl:268:29 */
  assign n2257 = n2239[452:312]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2258 = n2239[457:453]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2259 = n2247 ? n578 : n2258;
  /*# pemu_top.vhdl:268:29 */
  assign n2260 = n2239[583:458]; // extract
  /*# pemu_top.vhdl:268:29 */
  assign n2261 = {n2260, n2259, n2257, n2256, n2254, n2253, n2251, n2250, n2248};
  /*# pemu_top.vhdl:269:29 */
  assign n2262 = n582[1]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2263 = ~n2262;
  /*# pemu_top.vhdl:269:29 */
  assign n2264 = n582[0]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2265 = ~n2264;
  /*# pemu_top.vhdl:269:29 */
  assign n2266 = n2263 & n2265;
  /*# pemu_top.vhdl:269:29 */
  assign n2267 = n2263 & n2264;
  /*# pemu_top.vhdl:269:29 */
  assign n2268 = n2262 & n2265;
  /*# pemu_top.vhdl:269:29 */
  assign n2269 = n2262 & n2264;
  /*# pemu_top.vhdl:269:29 */
  assign n2270 = n2261[33:0]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2271 = n2261[35:34]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2272 = n2266 ? n584 : n2271;
  /*# pemu_top.vhdl:269:29 */
  assign n2273 = n2261[179:36]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2274 = n2261[181:180]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2275 = n2267 ? n584 : n2274;
  /*# pemu_top.vhdl:269:29 */
  assign n2276 = n2261[325:182]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2277 = n2261[327:326]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2278 = n2268 ? n584 : n2277;
  /*# pemu_top.vhdl:269:29 */
  assign n2279 = n2261[471:328]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2280 = n2261[473:472]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2281 = n2269 ? n584 : n2280;
  /*# pemu_top.vhdl:269:29 */
  assign n2282 = n2261[583:474]; // extract
  /*# pemu_top.vhdl:269:29 */
  assign n2283 = {n2282, n2281, n2279, n2278, n2276, n2275, n2273, n2272, n2270};
  /*# pemu_top.vhdl:271:29 */
  assign n2284 = n590[1]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2285 = ~n2284;
  /*# pemu_top.vhdl:271:29 */
  assign n2286 = n590[0]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2287 = ~n2286;
  /*# pemu_top.vhdl:271:29 */
  assign n2288 = n2285 & n2287;
  /*# pemu_top.vhdl:271:29 */
  assign n2289 = n2285 & n2286;
  /*# pemu_top.vhdl:271:29 */
  assign n2290 = n2284 & n2287;
  /*# pemu_top.vhdl:271:29 */
  assign n2291 = n2284 & n2286;
  /*# pemu_top.vhdl:271:29 */
  assign n2292 = cfg[35:0]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2293 = cfg[36]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2294 = n2288 ? n592 : n2293;
  /*# pemu_top.vhdl:271:29 */
  assign n2295 = cfg[181:37]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2296 = cfg[182]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2297 = n2289 ? n592 : n2296;
  /*# pemu_top.vhdl:271:29 */
  assign n2298 = cfg[327:183]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2299 = cfg[328]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2300 = n2290 ? n592 : n2299;
  /*# pemu_top.vhdl:271:29 */
  assign n2301 = cfg[473:329]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2302 = cfg[474]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2303 = n2291 ? n592 : n2302;
  /*# pemu_top.vhdl:271:29 */
  assign n2304 = cfg[583:475]; // extract
  /*# pemu_top.vhdl:271:29 */
  assign n2305 = {n2304, n2303, n2301, n2300, n2298, n2297, n2295, n2294, n2292};
  /*# pemu_top.vhdl:272:29 */
  assign n2306 = n596[1]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2307 = ~n2306;
  /*# pemu_top.vhdl:272:29 */
  assign n2308 = n596[0]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2309 = ~n2308;
  /*# pemu_top.vhdl:272:29 */
  assign n2310 = n2307 & n2309;
  /*# pemu_top.vhdl:272:29 */
  assign n2311 = n2307 & n2308;
  /*# pemu_top.vhdl:272:29 */
  assign n2312 = n2306 & n2309;
  /*# pemu_top.vhdl:272:29 */
  assign n2313 = n2306 & n2308;
  /*# pemu_top.vhdl:272:29 */
  assign n2314 = n2305[36:0]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2315 = n2305[37]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2316 = n2310 ? n598 : n2315;
  /*# pemu_top.vhdl:272:29 */
  assign n2317 = n2305[182:38]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2318 = n2305[183]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2319 = n2311 ? n598 : n2318;
  /*# pemu_top.vhdl:272:29 */
  assign n2320 = n2305[328:184]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2321 = n2305[329]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2322 = n2312 ? n598 : n2321;
  /*# pemu_top.vhdl:272:29 */
  assign n2323 = n2305[474:330]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2324 = n2305[475]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2325 = n2313 ? n598 : n2324;
  /*# pemu_top.vhdl:272:29 */
  assign n2326 = n2305[583:476]; // extract
  /*# pemu_top.vhdl:272:29 */
  assign n2327 = {n2326, n2325, n2323, n2322, n2320, n2319, n2317, n2316, n2314};
  /*# pemu_top.vhdl:273:29 */
  assign n2328 = n602[1]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2329 = ~n2328;
  /*# pemu_top.vhdl:273:29 */
  assign n2330 = n602[0]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2331 = ~n2330;
  /*# pemu_top.vhdl:273:29 */
  assign n2332 = n2329 & n2331;
  /*# pemu_top.vhdl:273:29 */
  assign n2333 = n2329 & n2330;
  /*# pemu_top.vhdl:273:29 */
  assign n2334 = n2328 & n2331;
  /*# pemu_top.vhdl:273:29 */
  assign n2335 = n2328 & n2330;
  /*# pemu_top.vhdl:273:29 */
  assign n2336 = n2327[37:0]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2337 = n2327[38]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2338 = n2332 ? n604 : n2337;
  /*# pemu_top.vhdl:273:29 */
  assign n2339 = n2327[183:39]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2340 = n2327[184]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2341 = n2333 ? n604 : n2340;
  /*# pemu_top.vhdl:273:29 */
  assign n2342 = n2327[329:185]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2343 = n2327[330]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2344 = n2334 ? n604 : n2343;
  /*# pemu_top.vhdl:273:29 */
  assign n2345 = n2327[475:331]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2346 = n2327[476]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2347 = n2335 ? n604 : n2346;
  /*# pemu_top.vhdl:273:29 */
  assign n2348 = n2327[583:477]; // extract
  /*# pemu_top.vhdl:273:29 */
  assign n2349 = {n2348, n2347, n2345, n2344, n2342, n2341, n2339, n2338, n2336};
  /*# pemu_top.vhdl:274:29 */
  assign n2350 = n608[1]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2351 = ~n2350;
  /*# pemu_top.vhdl:274:29 */
  assign n2352 = n608[0]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2353 = ~n2352;
  /*# pemu_top.vhdl:274:29 */
  assign n2354 = n2351 & n2353;
  /*# pemu_top.vhdl:274:29 */
  assign n2355 = n2351 & n2352;
  /*# pemu_top.vhdl:274:29 */
  assign n2356 = n2350 & n2353;
  /*# pemu_top.vhdl:274:29 */
  assign n2357 = n2350 & n2352;
  /*# pemu_top.vhdl:274:29 */
  assign n2358 = n2349[38:0]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2359 = n2349[39]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2360 = n2354 ? n610 : n2359;
  /*# pemu_top.vhdl:274:29 */
  assign n2361 = n2349[184:40]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2362 = n2349[185]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2363 = n2355 ? n610 : n2362;
  /*# pemu_top.vhdl:274:29 */
  assign n2364 = n2349[330:186]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2365 = n2349[331]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2366 = n2356 ? n610 : n2365;
  /*# pemu_top.vhdl:274:29 */
  assign n2367 = n2349[476:332]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2368 = n2349[477]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2369 = n2357 ? n610 : n2368;
  /*# pemu_top.vhdl:274:29 */
  assign n2370 = n2349[583:478]; // extract
  /*# pemu_top.vhdl:274:29 */
  assign n2371 = {n2370, n2369, n2367, n2366, n2364, n2363, n2361, n2360, n2358};
  /*# pemu_top.vhdl:275:29 */
  assign n2372 = n614[1]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2373 = ~n2372;
  /*# pemu_top.vhdl:275:29 */
  assign n2374 = n614[0]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2375 = ~n2374;
  /*# pemu_top.vhdl:275:29 */
  assign n2376 = n2373 & n2375;
  /*# pemu_top.vhdl:275:29 */
  assign n2377 = n2373 & n2374;
  /*# pemu_top.vhdl:275:29 */
  assign n2378 = n2372 & n2375;
  /*# pemu_top.vhdl:275:29 */
  assign n2379 = n2372 & n2374;
  /*# pemu_top.vhdl:275:29 */
  assign n2380 = n2371[19:0]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2381 = n2371[24:20]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2382 = n2376 ? n616 : n2381;
  /*# pemu_top.vhdl:275:29 */
  assign n2383 = n2371[165:25]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2384 = n2371[170:166]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2385 = n2377 ? n616 : n2384;
  /*# pemu_top.vhdl:275:29 */
  assign n2386 = n2371[311:171]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2387 = n2371[316:312]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2388 = n2378 ? n616 : n2387;
  /*# pemu_top.vhdl:275:29 */
  assign n2389 = n2371[457:317]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2390 = n2371[462:458]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2391 = n2379 ? n616 : n2390;
  /*# pemu_top.vhdl:275:29 */
  assign n2392 = n2371[583:463]; // extract
  /*# pemu_top.vhdl:275:29 */
  assign n2393 = {n2392, n2391, n2389, n2388, n2386, n2385, n2383, n2382, n2380};
  /*# pemu_top.vhdl:277:29 */
  assign n2394 = n622[1]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2395 = ~n2394;
  /*# pemu_top.vhdl:277:29 */
  assign n2396 = n622[0]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2397 = ~n2396;
  /*# pemu_top.vhdl:277:29 */
  assign n2398 = n2395 & n2397;
  /*# pemu_top.vhdl:277:29 */
  assign n2399 = n2395 & n2396;
  /*# pemu_top.vhdl:277:29 */
  assign n2400 = n2394 & n2397;
  /*# pemu_top.vhdl:277:29 */
  assign n2401 = n2394 & n2396;
  /*# pemu_top.vhdl:277:29 */
  assign n2402 = cfg[45:0]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2403 = cfg[51:46]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2404 = n2398 ? n624 : n2403;
  /*# pemu_top.vhdl:277:29 */
  assign n2405 = cfg[191:52]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2406 = cfg[197:192]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2407 = n2399 ? n624 : n2406;
  /*# pemu_top.vhdl:277:29 */
  assign n2408 = cfg[337:198]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2409 = cfg[343:338]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2410 = n2400 ? n624 : n2409;
  /*# pemu_top.vhdl:277:29 */
  assign n2411 = cfg[483:344]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2412 = cfg[489:484]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2413 = n2401 ? n624 : n2412;
  /*# pemu_top.vhdl:277:29 */
  assign n2414 = cfg[583:490]; // extract
  /*# pemu_top.vhdl:277:29 */
  assign n2415 = {n2414, n2413, n2411, n2410, n2408, n2407, n2405, n2404, n2402};
  /*# pemu_top.vhdl:278:29 */
  assign n2416 = n628[1]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2417 = ~n2416;
  /*# pemu_top.vhdl:278:29 */
  assign n2418 = n628[0]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2419 = ~n2418;
  /*# pemu_top.vhdl:278:29 */
  assign n2420 = n2417 & n2419;
  /*# pemu_top.vhdl:278:29 */
  assign n2421 = n2417 & n2418;
  /*# pemu_top.vhdl:278:29 */
  assign n2422 = n2416 & n2419;
  /*# pemu_top.vhdl:278:29 */
  assign n2423 = n2416 & n2418;
  /*# pemu_top.vhdl:278:29 */
  assign n2424 = n2415[39:0]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2425 = n2415[45:40]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2426 = n2420 ? n630 : n2425;
  /*# pemu_top.vhdl:278:29 */
  assign n2427 = n2415[185:46]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2428 = n2415[191:186]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2429 = n2421 ? n630 : n2428;
  /*# pemu_top.vhdl:278:29 */
  assign n2430 = n2415[331:192]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2431 = n2415[337:332]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2432 = n2422 ? n630 : n2431;
  /*# pemu_top.vhdl:278:29 */
  assign n2433 = n2415[477:338]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2434 = n2415[483:478]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2435 = n2423 ? n630 : n2434;
  /*# pemu_top.vhdl:278:29 */
  assign n2436 = n2415[583:484]; // extract
  /*# pemu_top.vhdl:278:29 */
  assign n2437 = {n2436, n2435, n2433, n2432, n2430, n2429, n2427, n2426, n2424};
  /*# pemu_top.vhdl:280:29 */
  assign n2438 = n636[1]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2439 = ~n2438;
  /*# pemu_top.vhdl:280:29 */
  assign n2440 = n636[0]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2441 = ~n2440;
  /*# pemu_top.vhdl:280:29 */
  assign n2442 = n2439 & n2441;
  /*# pemu_top.vhdl:280:29 */
  assign n2443 = n2439 & n2440;
  /*# pemu_top.vhdl:280:29 */
  assign n2444 = n2438 & n2441;
  /*# pemu_top.vhdl:280:29 */
  assign n2445 = n2438 & n2440;
  /*# pemu_top.vhdl:280:29 */
  assign n2446 = cfg[51:0]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2447 = cfg[57:52]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2448 = n2442 ? n638 : n2447;
  /*# pemu_top.vhdl:280:29 */
  assign n2449 = cfg[197:58]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2450 = cfg[203:198]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2451 = n2443 ? n638 : n2450;
  /*# pemu_top.vhdl:280:29 */
  assign n2452 = cfg[343:204]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2453 = cfg[349:344]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2454 = n2444 ? n638 : n2453;
  /*# pemu_top.vhdl:280:29 */
  assign n2455 = cfg[489:350]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2456 = cfg[495:490]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2457 = n2445 ? n638 : n2456;
  /*# pemu_top.vhdl:280:29 */
  assign n2458 = cfg[583:496]; // extract
  /*# pemu_top.vhdl:280:29 */
  assign n2459 = {n2458, n2457, n2455, n2454, n2452, n2451, n2449, n2448, n2446};
  /*# pemu_top.vhdl:281:29 */
  assign n2460 = n642[1]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2461 = ~n2460;
  /*# pemu_top.vhdl:281:29 */
  assign n2462 = n642[0]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2463 = ~n2462;
  /*# pemu_top.vhdl:281:29 */
  assign n2464 = n2461 & n2463;
  /*# pemu_top.vhdl:281:29 */
  assign n2465 = n2461 & n2462;
  /*# pemu_top.vhdl:281:29 */
  assign n2466 = n2460 & n2463;
  /*# pemu_top.vhdl:281:29 */
  assign n2467 = n2460 & n2462;
  /*# pemu_top.vhdl:281:29 */
  assign n2468 = n2459[57:0]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2469 = n2459[63:58]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2470 = n2464 ? n644 : n2469;
  /*# pemu_top.vhdl:281:29 */
  assign n2471 = n2459[203:64]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2472 = n2459[209:204]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2473 = n2465 ? n644 : n2472;
  /*# pemu_top.vhdl:281:29 */
  assign n2474 = n2459[349:210]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2475 = n2459[355:350]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2476 = n2466 ? n644 : n2475;
  /*# pemu_top.vhdl:281:29 */
  assign n2477 = n2459[495:356]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2478 = n2459[501:496]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2479 = n2467 ? n644 : n2478;
  /*# pemu_top.vhdl:281:29 */
  assign n2480 = n2459[583:502]; // extract
  /*# pemu_top.vhdl:281:29 */
  assign n2481 = {n2480, n2479, n2477, n2476, n2474, n2473, n2471, n2470, n2468};
  /*# pemu_top.vhdl:282:35 */
  assign n2482 = n650[1]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2483 = ~n2482;
  /*# pemu_top.vhdl:282:35 */
  assign n2484 = n650[0]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2485 = ~n2484;
  /*# pemu_top.vhdl:282:35 */
  assign n2486 = n2483 & n2485;
  /*# pemu_top.vhdl:282:35 */
  assign n2487 = n2483 & n2484;
  /*# pemu_top.vhdl:282:35 */
  assign n2488 = n2482 & n2485;
  /*# pemu_top.vhdl:282:35 */
  assign n2489 = n2482 & n2484;
  /*# pemu_top.vhdl:282:35 */
  assign n2490 = cfg[63:0]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2491 = cfg[79:64]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2492 = n2486 ? wdat : n2491;
  /*# pemu_top.vhdl:282:35 */
  assign n2493 = cfg[209:80]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2494 = cfg[225:210]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2495 = n2487 ? wdat : n2494;
  /*# pemu_top.vhdl:282:35 */
  assign n2496 = cfg[355:226]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2497 = cfg[371:356]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2498 = n2488 ? wdat : n2497;
  /*# pemu_top.vhdl:282:35 */
  assign n2499 = cfg[501:372]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2500 = cfg[517:502]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2501 = n2489 ? wdat : n2500;
  /*# pemu_top.vhdl:282:35 */
  assign n2502 = cfg[583:518]; // extract
  /*# pemu_top.vhdl:282:35 */
  assign n2503 = {n2502, n2501, n2499, n2498, n2496, n2495, n2493, n2492, n2490};
  /*# pemu_top.vhdl:283:35 */
  assign n2504 = n657[1]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2505 = ~n2504;
  /*# pemu_top.vhdl:283:35 */
  assign n2506 = n657[0]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2507 = ~n2506;
  /*# pemu_top.vhdl:283:35 */
  assign n2508 = n2505 & n2507;
  /*# pemu_top.vhdl:283:35 */
  assign n2509 = n2505 & n2506;
  /*# pemu_top.vhdl:283:35 */
  assign n2510 = n2504 & n2507;
  /*# pemu_top.vhdl:283:35 */
  assign n2511 = n2504 & n2506;
  /*# pemu_top.vhdl:283:35 */
  assign n2512 = cfg[79:0]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2513 = cfg[95:80]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2514 = n2508 ? wdat : n2513;
  /*# pemu_top.vhdl:283:35 */
  assign n2515 = cfg[225:96]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2516 = cfg[241:226]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2517 = n2509 ? wdat : n2516;
  /*# pemu_top.vhdl:283:35 */
  assign n2518 = cfg[371:242]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2519 = cfg[387:372]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2520 = n2510 ? wdat : n2519;
  /*# pemu_top.vhdl:283:35 */
  assign n2521 = cfg[517:388]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2522 = cfg[533:518]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2523 = n2511 ? wdat : n2522;
  /*# pemu_top.vhdl:283:35 */
  assign n2524 = cfg[583:534]; // extract
  /*# pemu_top.vhdl:283:35 */
  assign n2525 = {n2524, n2523, n2521, n2520, n2518, n2517, n2515, n2514, n2512};
  /*# pemu_top.vhdl:284:35 */
  assign n2526 = n664[1]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2527 = ~n2526;
  /*# pemu_top.vhdl:284:35 */
  assign n2528 = n664[0]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2529 = ~n2528;
  /*# pemu_top.vhdl:284:35 */
  assign n2530 = n2527 & n2529;
  /*# pemu_top.vhdl:284:35 */
  assign n2531 = n2527 & n2528;
  /*# pemu_top.vhdl:284:35 */
  assign n2532 = n2526 & n2529;
  /*# pemu_top.vhdl:284:35 */
  assign n2533 = n2526 & n2528;
  /*# pemu_top.vhdl:284:35 */
  assign n2534 = tx_lo[15:0]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2535 = n2530 ? wdat : n2534;
  /*# pemu_top.vhdl:284:35 */
  assign n2536 = tx_lo[31:16]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2537 = n2531 ? wdat : n2536;
  /*# pemu_top.vhdl:284:35 */
  assign n2538 = tx_lo[47:32]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2539 = n2532 ? wdat : n2538;
  /*# pemu_top.vhdl:284:35 */
  assign n2540 = tx_lo[63:48]; // extract
  /*# pemu_top.vhdl:284:35 */
  assign n2541 = n2533 ? wdat : n2540;
  /*# pemu_top.vhdl:284:35 */
  assign n2542 = {n2541, n2539, n2537, n2535};
  /*# pemu_top.vhdl:285:36 */
  assign n2543 = n671[1]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2544 = ~n2543;
  /*# pemu_top.vhdl:285:36 */
  assign n2545 = n671[0]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2546 = ~n2545;
  /*# pemu_top.vhdl:285:36 */
  assign n2547 = n2544 & n2546;
  /*# pemu_top.vhdl:285:36 */
  assign n2548 = n2544 & n2545;
  /*# pemu_top.vhdl:285:36 */
  assign n2549 = n2543 & n2546;
  /*# pemu_top.vhdl:285:36 */
  assign n2550 = n2543 & n2545;
  /*# pemu_top.vhdl:285:36 */
  assign n2551 = cfg[95:0]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2552 = cfg[111:96]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2553 = n2547 ? wdat : n2552;
  /*# pemu_top.vhdl:285:36 */
  assign n2554 = cfg[241:112]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2555 = cfg[257:242]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2556 = n2548 ? wdat : n2555;
  /*# pemu_top.vhdl:285:36 */
  assign n2557 = cfg[387:258]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2558 = cfg[403:388]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2559 = n2549 ? wdat : n2558;
  /*# pemu_top.vhdl:285:36 */
  assign n2560 = cfg[533:404]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2561 = cfg[549:534]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2562 = n2550 ? wdat : n2561;
  /*# pemu_top.vhdl:285:36 */
  assign n2563 = cfg[583:550]; // extract
  /*# pemu_top.vhdl:285:36 */
  assign n2564 = {n2563, n2562, n2560, n2559, n2557, n2556, n2554, n2553, n2551};
  /*# pemu_top.vhdl:286:36 */
  assign n2565 = n678[1]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2566 = ~n2565;
  /*# pemu_top.vhdl:286:36 */
  assign n2567 = n678[0]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2568 = ~n2567;
  /*# pemu_top.vhdl:286:36 */
  assign n2569 = n2566 & n2568;
  /*# pemu_top.vhdl:286:36 */
  assign n2570 = n2566 & n2567;
  /*# pemu_top.vhdl:286:36 */
  assign n2571 = n2565 & n2568;
  /*# pemu_top.vhdl:286:36 */
  assign n2572 = n2565 & n2567;
  /*# pemu_top.vhdl:286:36 */
  assign n2573 = cfg[111:0]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2574 = cfg[127:112]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2575 = n2569 ? wdat : n2574;
  /*# pemu_top.vhdl:286:36 */
  assign n2576 = cfg[257:128]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2577 = cfg[273:258]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2578 = n2570 ? wdat : n2577;
  /*# pemu_top.vhdl:286:36 */
  assign n2579 = cfg[403:274]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2580 = cfg[419:404]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2581 = n2571 ? wdat : n2580;
  /*# pemu_top.vhdl:286:36 */
  assign n2582 = cfg[549:420]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2583 = cfg[565:550]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2584 = n2572 ? wdat : n2583;
  /*# pemu_top.vhdl:286:36 */
  assign n2585 = cfg[583:566]; // extract
  /*# pemu_top.vhdl:286:36 */
  assign n2586 = {n2585, n2584, n2582, n2581, n2579, n2578, n2576, n2575, n2573};
  /*# pemu_top.vhdl:288:29 */
  assign n2587 = n685[1]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2588 = ~n2587;
  /*# pemu_top.vhdl:288:29 */
  assign n2589 = n685[0]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2590 = ~n2589;
  /*# pemu_top.vhdl:288:29 */
  assign n2591 = n2588 & n2590;
  /*# pemu_top.vhdl:288:29 */
  assign n2592 = n2588 & n2589;
  /*# pemu_top.vhdl:288:29 */
  assign n2593 = n2587 & n2590;
  /*# pemu_top.vhdl:288:29 */
  assign n2594 = n2587 & n2589;
  /*# pemu_top.vhdl:288:29 */
  assign n2595 = cfg[127:0]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2596 = cfg[128]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2597 = n2591 ? n687 : n2596;
  /*# pemu_top.vhdl:288:29 */
  assign n2598 = cfg[273:129]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2599 = cfg[274]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2600 = n2592 ? n687 : n2599;
  /*# pemu_top.vhdl:288:29 */
  assign n2601 = cfg[419:275]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2602 = cfg[420]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2603 = n2593 ? n687 : n2602;
  /*# pemu_top.vhdl:288:29 */
  assign n2604 = cfg[565:421]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2605 = cfg[566]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2606 = n2594 ? n687 : n2605;
  /*# pemu_top.vhdl:288:29 */
  assign n2607 = cfg[583:567]; // extract
  /*# pemu_top.vhdl:288:29 */
  assign n2608 = {n2607, n2606, n2604, n2603, n2601, n2600, n2598, n2597, n2595};
  /*# pemu_top.vhdl:289:29 */
  assign n2609 = n691[1]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2610 = ~n2609;
  /*# pemu_top.vhdl:289:29 */
  assign n2611 = n691[0]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2612 = ~n2611;
  /*# pemu_top.vhdl:289:29 */
  assign n2613 = n2610 & n2612;
  /*# pemu_top.vhdl:289:29 */
  assign n2614 = n2610 & n2611;
  /*# pemu_top.vhdl:289:29 */
  assign n2615 = n2609 & n2612;
  /*# pemu_top.vhdl:289:29 */
  assign n2616 = n2609 & n2611;
  /*# pemu_top.vhdl:289:29 */
  assign n2617 = n2608[128:0]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2618 = n2608[129]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2619 = n2613 ? n693 : n2618;
  /*# pemu_top.vhdl:289:29 */
  assign n2620 = n2608[274:130]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2621 = n2608[275]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2622 = n2614 ? n693 : n2621;
  /*# pemu_top.vhdl:289:29 */
  assign n2623 = n2608[420:276]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2624 = n2608[421]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2625 = n2615 ? n693 : n2624;
  /*# pemu_top.vhdl:289:29 */
  assign n2626 = n2608[566:422]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2627 = n2608[567]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2628 = n2616 ? n693 : n2627;
  /*# pemu_top.vhdl:289:29 */
  assign n2629 = n2608[583:568]; // extract
  /*# pemu_top.vhdl:289:29 */
  assign n2630 = {n2629, n2628, n2626, n2625, n2623, n2622, n2620, n2619, n2617};
  /*# pemu_top.vhdl:290:29 */
  assign n2631 = n697[1]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2632 = ~n2631;
  /*# pemu_top.vhdl:290:29 */
  assign n2633 = n697[0]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2634 = ~n2633;
  /*# pemu_top.vhdl:290:29 */
  assign n2635 = n2632 & n2634;
  /*# pemu_top.vhdl:290:29 */
  assign n2636 = n2632 & n2633;
  /*# pemu_top.vhdl:290:29 */
  assign n2637 = n2631 & n2634;
  /*# pemu_top.vhdl:290:29 */
  assign n2638 = n2631 & n2633;
  /*# pemu_top.vhdl:290:29 */
  assign n2639 = n2630[129:0]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2640 = n2630[130]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2641 = n2635 ? n699 : n2640;
  /*# pemu_top.vhdl:290:29 */
  assign n2642 = n2630[275:131]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2643 = n2630[276]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2644 = n2636 ? n699 : n2643;
  /*# pemu_top.vhdl:290:29 */
  assign n2645 = n2630[421:277]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2646 = n2630[422]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2647 = n2637 ? n699 : n2646;
  /*# pemu_top.vhdl:290:29 */
  assign n2648 = n2630[567:423]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2649 = n2630[568]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2650 = n2638 ? n699 : n2649;
  /*# pemu_top.vhdl:290:29 */
  assign n2651 = n2630[583:569]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n2652 = {n2651, n2650, n2648, n2647, n2645, n2644, n2642, n2641, n2639};
  /*# pemu_top.vhdl:291:29 */
  assign n2653 = n703[1]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2654 = ~n2653;
  /*# pemu_top.vhdl:291:29 */
  assign n2655 = n703[0]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2656 = ~n2655;
  /*# pemu_top.vhdl:291:29 */
  assign n2657 = n2654 & n2656;
  /*# pemu_top.vhdl:291:29 */
  assign n2658 = n2654 & n2655;
  /*# pemu_top.vhdl:291:29 */
  assign n2659 = n2653 & n2656;
  /*# pemu_top.vhdl:291:29 */
  assign n2660 = n2653 & n2655;
  /*# pemu_top.vhdl:291:29 */
  assign n2661 = n2652[130:0]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2662 = n2652[131]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2663 = n2657 ? n705 : n2662;
  /*# pemu_top.vhdl:291:29 */
  assign n2664 = n2652[276:132]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2665 = n2652[277]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2666 = n2658 ? n705 : n2665;
  /*# pemu_top.vhdl:291:29 */
  assign n2667 = n2652[422:278]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2668 = n2652[423]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2669 = n2659 ? n705 : n2668;
  /*# pemu_top.vhdl:291:29 */
  assign n2670 = n2652[568:424]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2671 = n2652[569]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2672 = n2660 ? n705 : n2671;
  /*# pemu_top.vhdl:291:29 */
  assign n2673 = n2652[583:570]; // extract
  /*# pemu_top.vhdl:291:29 */
  assign n2674 = {n2673, n2672, n2670, n2669, n2667, n2666, n2664, n2663, n2661};
  /*# pemu_top.vhdl:292:29 */
  assign n2675 = n709[1]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2676 = ~n2675;
  /*# pemu_top.vhdl:292:29 */
  assign n2677 = n709[0]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2678 = ~n2677;
  /*# pemu_top.vhdl:292:29 */
  assign n2679 = n2676 & n2678;
  /*# pemu_top.vhdl:292:29 */
  assign n2680 = n2676 & n2677;
  /*# pemu_top.vhdl:292:29 */
  assign n2681 = n2675 & n2678;
  /*# pemu_top.vhdl:292:29 */
  assign n2682 = n2675 & n2677;
  /*# pemu_top.vhdl:292:29 */
  assign n2683 = n2674[131:0]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2684 = n2674[132]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2685 = n2679 ? n711 : n2684;
  /*# pemu_top.vhdl:292:29 */
  assign n2686 = n2674[277:133]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2687 = n2674[278]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2688 = n2680 ? n711 : n2687;
  /*# pemu_top.vhdl:292:29 */
  assign n2689 = n2674[423:279]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2690 = n2674[424]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2691 = n2681 ? n711 : n2690;
  /*# pemu_top.vhdl:292:29 */
  assign n2692 = n2674[569:425]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2693 = n2674[570]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2694 = n2682 ? n711 : n2693;
  /*# pemu_top.vhdl:292:29 */
  assign n2695 = n2674[583:571]; // extract
  /*# pemu_top.vhdl:292:29 */
  assign n2696 = {n2695, n2694, n2692, n2691, n2689, n2688, n2686, n2685, n2683};
  /*# pemu_top.vhdl:293:29 */
  assign n2697 = n715[1]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2698 = ~n2697;
  /*# pemu_top.vhdl:293:29 */
  assign n2699 = n715[0]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2700 = ~n2699;
  /*# pemu_top.vhdl:293:29 */
  assign n2701 = n2698 & n2700;
  /*# pemu_top.vhdl:293:29 */
  assign n2702 = n2698 & n2699;
  /*# pemu_top.vhdl:293:29 */
  assign n2703 = n2697 & n2700;
  /*# pemu_top.vhdl:293:29 */
  assign n2704 = n2697 & n2699;
  /*# pemu_top.vhdl:293:29 */
  assign n2705 = n2696[132:0]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2706 = n2696[133]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2707 = n2701 ? n717 : n2706;
  /*# pemu_top.vhdl:293:29 */
  assign n2708 = n2696[278:134]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2709 = n2696[279]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2710 = n2702 ? n717 : n2709;
  /*# pemu_top.vhdl:293:29 */
  assign n2711 = n2696[424:280]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2712 = n2696[425]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2713 = n2703 ? n717 : n2712;
  /*# pemu_top.vhdl:293:29 */
  assign n2714 = n2696[570:426]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2715 = n2696[571]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2716 = n2704 ? n717 : n2715;
  /*# pemu_top.vhdl:293:29 */
  assign n2717 = n2696[583:572]; // extract
  /*# pemu_top.vhdl:293:29 */
  assign n2718 = {n2717, n2716, n2714, n2713, n2711, n2710, n2708, n2707, n2705};
  /*# pemu_top.vhdl:294:29 */
  assign n2719 = n721[1]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2720 = ~n2719;
  /*# pemu_top.vhdl:294:29 */
  assign n2721 = n721[0]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2722 = ~n2721;
  /*# pemu_top.vhdl:294:29 */
  assign n2723 = n2720 & n2722;
  /*# pemu_top.vhdl:294:29 */
  assign n2724 = n2720 & n2721;
  /*# pemu_top.vhdl:294:29 */
  assign n2725 = n2719 & n2722;
  /*# pemu_top.vhdl:294:29 */
  assign n2726 = n2719 & n2721;
  /*# pemu_top.vhdl:294:29 */
  assign n2727 = n2718[133:0]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2728 = n2718[136:134]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2729 = n2723 ? n723 : n2728;
  /*# pemu_top.vhdl:294:29 */
  assign n2730 = n2718[279:137]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2731 = n2718[282:280]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2732 = n2724 ? n723 : n2731;
  /*# pemu_top.vhdl:294:29 */
  assign n2733 = n2718[425:283]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2734 = n2718[428:426]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2735 = n2725 ? n723 : n2734;
  /*# pemu_top.vhdl:294:29 */
  assign n2736 = n2718[571:429]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2737 = n2718[574:572]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2738 = n2726 ? n723 : n2737;
  /*# pemu_top.vhdl:294:29 */
  assign n2739 = n2718[583:575]; // extract
  /*# pemu_top.vhdl:294:29 */
  assign n2740 = {n2739, n2738, n2736, n2735, n2733, n2732, n2730, n2729, n2727};
  /*# pemu_top.vhdl:296:29 */
  assign n2741 = n729[1]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2742 = ~n2741;
  /*# pemu_top.vhdl:296:29 */
  assign n2743 = n729[0]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2744 = ~n2743;
  /*# pemu_top.vhdl:296:29 */
  assign n2745 = n2742 & n2744;
  /*# pemu_top.vhdl:296:29 */
  assign n2746 = n2742 & n2743;
  /*# pemu_top.vhdl:296:29 */
  assign n2747 = n2741 & n2744;
  /*# pemu_top.vhdl:296:29 */
  assign n2748 = n2741 & n2743;
  /*# pemu_top.vhdl:296:29 */
  assign n2749 = cfg[137:0]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2750 = cfg[141:138]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2751 = n2745 ? n731 : n2750;
  /*# pemu_top.vhdl:296:29 */
  assign n2752 = cfg[283:142]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2753 = cfg[287:284]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2754 = n2746 ? n731 : n2753;
  /*# pemu_top.vhdl:296:29 */
  assign n2755 = cfg[429:288]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2756 = cfg[433:430]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2757 = n2747 ? n731 : n2756;
  /*# pemu_top.vhdl:296:29 */
  assign n2758 = cfg[575:434]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2759 = cfg[579:576]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2760 = n2748 ? n731 : n2759;
  /*# pemu_top.vhdl:296:29 */
  assign n2761 = cfg[583:580]; // extract
  /*# pemu_top.vhdl:296:29 */
  assign n2762 = {n2761, n2760, n2758, n2757, n2755, n2754, n2752, n2751, n2749};
  /*# pemu_top.vhdl:297:29 */
  assign n2763 = n735[1]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2764 = ~n2763;
  /*# pemu_top.vhdl:297:29 */
  assign n2765 = n735[0]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2766 = ~n2765;
  /*# pemu_top.vhdl:297:29 */
  assign n2767 = n2764 & n2766;
  /*# pemu_top.vhdl:297:29 */
  assign n2768 = n2764 & n2765;
  /*# pemu_top.vhdl:297:29 */
  assign n2769 = n2763 & n2766;
  /*# pemu_top.vhdl:297:29 */
  assign n2770 = n2763 & n2765;
  /*# pemu_top.vhdl:297:29 */
  assign n2771 = n2762[141:0]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2772 = n2762[145:142]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2773 = n2767 ? n737 : n2772;
  /*# pemu_top.vhdl:297:29 */
  assign n2774 = n2762[287:146]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2775 = n2762[291:288]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2776 = n2768 ? n737 : n2775;
  /*# pemu_top.vhdl:297:29 */
  assign n2777 = n2762[433:292]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2778 = n2762[437:434]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2779 = n2769 ? n737 : n2778;
  /*# pemu_top.vhdl:297:29 */
  assign n2780 = n2762[579:438]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2781 = n2762[583:580]; // extract
  /*# pemu_top.vhdl:297:29 */
  assign n2782 = n2770 ? n737 : n2781;
  /*# pemu_top.vhdl:297:29 */
  assign n2783 = {n2782, n2780, n2779, n2777, n2776, n2774, n2773, n2771};
  /*# pemu_top.vhdl:298:29 */
  assign n2784 = n741[1]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2785 = ~n2784;
  /*# pemu_top.vhdl:298:29 */
  assign n2786 = n741[0]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2787 = ~n2786;
  /*# pemu_top.vhdl:298:29 */
  assign n2788 = n2785 & n2787;
  /*# pemu_top.vhdl:298:29 */
  assign n2789 = n2785 & n2786;
  /*# pemu_top.vhdl:298:29 */
  assign n2790 = n2784 & n2787;
  /*# pemu_top.vhdl:298:29 */
  assign n2791 = n2784 & n2786;
  /*# pemu_top.vhdl:298:29 */
  assign n2792 = n2783[136:0]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2793 = n2783[137]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2794 = n2788 ? n743 : n2793;
  /*# pemu_top.vhdl:298:29 */
  assign n2795 = n2783[282:138]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2796 = n2783[283]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2797 = n2789 ? n743 : n2796;
  /*# pemu_top.vhdl:298:29 */
  assign n2798 = n2783[428:284]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2799 = n2783[429]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2800 = n2790 ? n743 : n2799;
  /*# pemu_top.vhdl:298:29 */
  assign n2801 = n2783[574:430]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2802 = n2783[575]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2803 = n2791 ? n743 : n2802;
  /*# pemu_top.vhdl:298:29 */
  assign n2804 = n2783[583:576]; // extract
  /*# pemu_top.vhdl:298:29 */
  assign n2805 = {n2804, n2803, n2801, n2800, n2798, n2797, n2795, n2794, n2792};
  /*# pemu_top.vhdl:329:42 */
  assign n2806 = instr_arr[n1653 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:347:64 */
  assign n2807 = pc_dbg[n1726 * 6 +: 6]; //(Bmux)
  /*# pemu_top.vhdl:347:91 */
  assign n2808 = enable[n1731 * 1 +: 1]; //(Bmux)
  /*# pemu_top.vhdl:349:68 */
  assign n2809 = rx_data[n1739 * 32 +: 32]; //(Bmux)
  /*# pemu_top.vhdl:349:70 */
  assign n2810 = n2809[15:0]; // extract
  /*# pemu_top.vhdl:350:70 */
  assign n2811 = rx_data[127:16]; // extract
  /*# pemu_top.vhdl:350:68 */
  assign n2813 = {16'bX, n2811};
  /*# pemu_top.vhdl:350:68 */
  assign n2814 = n2813[n1748 * 32 +: 32]; //(Bmux)
  /*# pemu_top.vhdl:350:70 */
  assign n2815 = n2814[15:0]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2816 = n1744[1]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2817 = ~n2816;
  /*# pemu_top.vhdl:350:29 */
  assign n2818 = n1744[0]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2819 = ~n2818;
  /*# pemu_top.vhdl:350:29 */
  assign n2820 = n2817 & n2819;
  /*# pemu_top.vhdl:350:29 */
  assign n2821 = n2817 & n2818;
  /*# pemu_top.vhdl:350:29 */
  assign n2822 = n2816 & n2819;
  /*# pemu_top.vhdl:350:29 */
  assign n2823 = n2816 & n2818;
  /*# pemu_top.vhdl:350:29 */
  assign n2824 = rx_hold[15:0]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2825 = n2820 ? n2815 : n2824;
  /*# pemu_top.vhdl:350:29 */
  assign n2826 = rx_hold[31:16]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2827 = n2821 ? n2815 : n2826;
  /*# pemu_top.vhdl:350:29 */
  assign n2828 = rx_hold[47:32]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2829 = n2822 ? n2815 : n2828;
  /*# pemu_top.vhdl:350:29 */
  assign n2830 = rx_hold[63:48]; // extract
  /*# pemu_top.vhdl:350:29 */
  assign n2831 = n2823 ? n2815 : n2830;
  /*# pemu_top.vhdl:350:29 */
  assign n2832 = {n2831, n2829, n2827, n2825};
  /*# pemu_top.vhdl:351:55 */
  assign n2833 = rx_hold[n1756 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:353:64 */
  assign n2834 = pc_dbg[n1763 * 6 +: 6]; //(Bmux)
  /*# pemu_top.vhdl:353:82 */
  assign n2835 = f_dbg[n1768 * 1 +: 1]; //(Bmux)
  /*# pemu_top.vhdl:354:70 */
  assign n2836 = rx_lvl[n1776 * 3 +: 3]; //(Bmux)
  /*# pemu_top.vhdl:355:64 */
  assign n2837 = tx_lvl[n1784 * 3 +: 3]; //(Bmux)
endmodule

