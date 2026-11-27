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
  wire [95:0] n3327;
  wire [430:0] r;
  wire [430:0] rin;
  wire [5:0] n3340;
  wire [5:0] n3341;
  wire n3342;
  wire [2:0] n3343;
  wire [2:0] n3344;
  wire [31:0] n3345;
  wire n3396;
  wire [31:0] n3397;
  wire n3398;
  wire n3399;
  wire n3400;
  wire [5:0] n3401;
  wire [30:0] n3402;
  wire n3404;
  wire n3405;
  wire [4:0] n3406;
  wire n3412;
  wire n3415;
  wire n3416;
  wire n3419;
  wire n3420;
  wire n3421;
  wire n3422;
  wire n3423;
  wire [31:0] n3425;
  wire n3427;
  wire [31:0] n3428;
  wire n3430;
  wire n3431;
  wire [31:0] n3435;
  wire n3437;
  wire n3438;
  wire [31:0] n3439;
  wire [32:0] n3441;
  wire [31:0] n3442;
  wire [32:0] n3444;
  wire [32:0] n3445;
  wire n3446;
  wire [31:0] n3447;
  wire [31:0] n3448;
  wire [31:0] n3449;
  wire [7:0] n3450;
  wire [223:0] n3451;
  wire n3453;
  wire [2:0] n3456;
  wire [3:0] n3458;
  wire [3:0] n3460;
  wire [30:0] n3461;
  wire n3463;
  wire [3:0] n3464;
  wire [3:0] n3466;
  wire [1:0] n3467;
  wire [2:0] n3469;
  wire n3470;
  wire [31:0] n3471;
  wire [31:0] n3473;
  wire [2:0] n3474;
  wire [2:0] n3475;
  wire [30:0] n3476;
  wire [3:0] n3478;
  wire [3:0] n3479;
  wire [31:0] n3480;
  wire [31:0] n3482;
  wire [30:0] n3483;
  wire [3:0] n3484;
  wire [31:0] n3485;
  wire n3487;
  wire n3488;
  wire [31:0] n3489;
  wire n3491;
  wire n3492;
  wire [1:0] n3493;
  wire [1:0] n3497;
  wire n3502;
  wire [3:0] n3503;
  wire [1:0] n3504;
  wire [30:0] n3505;
  wire n3507;
  wire n3508;
  wire [4:0] n3510;
  wire [1:0] n3511;
  wire [30:0] n3512;
  wire [31:0] n3519;
  wire n3521;
  wire [31:0] n3522;
  wire n3524;
  wire [31:0] n3526;
  wire [31:0] n3528;
  wire [31:0] n3530;
  wire [31:0] n3532;
  wire [30:0] n3534;
  wire [4:0] n3537;
  wire [1:0] n3538;
  wire [30:0] n3539;
  wire [31:0] n3540;
  wire [31:0] n3546;
  wire n3548;
  wire [31:0] n3549;
  wire n3551;
  wire [31:0] n3553;
  wire [31:0] n3555;
  wire [31:0] n3557;
  wire [31:0] n3559;
  wire [31:0] n3561;
  wire [30:0] n3562;
  wire [31:0] n3565;
  wire [31:0] n3567;
  wire [4:0] n3568;
  wire [30:0] n3569;
  wire [4:0] n3571;
  wire [30:0] n3572;
  wire n3574;
  wire [5:0] n3576;
  wire [4:0] n3577;
  wire [5:0] n3579;
  wire [31:0] n3580;
  wire n3582;
  wire [31:0] n3584;
  wire [30:0] n3585;
  wire [31:0] n3587;
  wire [31:0] n3589;
  wire [2:0] n3591;
  wire [30:0] n3592;
  wire [31:0] n3593;
  wire [31:0] n3594;
  wire [31:0] n3595;
  wire [31:0] n3596;
  wire n3602;
  wire n3604;
  wire n3606;
  wire n3609;
  wire n3611;
  wire n3613;
  wire n3615;
  wire [6:0] n3616;
  reg [31:0] n3617;
  wire [31:0] n3618;
  wire n3620;
  wire n3621;
  wire n3622;
  wire n3623;
  wire [31:0] n3624;
  wire n3626;
  wire [31:0] n3627;
  wire [31:0] n3628;
  wire [31:0] n3629;
  wire n3636;
  wire n3639;
  wire n3641;
  wire n3643;
  wire n3645;
  wire n3647;
  wire n3649;
  wire n3651;
  wire n3653;
  wire n3655;
  wire n3657;
  wire n3659;
  wire n3661;
  wire n3663;
  wire n3665;
  wire n3667;
  wire n3669;
  wire n3671;
  wire n3673;
  wire n3675;
  wire n3677;
  wire n3679;
  wire n3681;
  wire n3683;
  wire n3685;
  wire n3687;
  wire n3689;
  wire n3691;
  wire n3693;
  wire n3695;
  wire n3697;
  wire n3699;
  wire [31:0] n3700;
  wire [31:0] n3701;
  wire [30:0] n3702;
  wire [31:0] n3703;
  wire n3710;
  wire n3713;
  wire n3715;
  wire n3717;
  wire n3719;
  wire n3721;
  wire n3723;
  wire n3725;
  wire n3727;
  wire n3729;
  wire n3731;
  wire n3733;
  wire n3735;
  wire n3737;
  wire n3739;
  wire n3741;
  wire n3743;
  wire n3745;
  wire n3747;
  wire n3749;
  wire n3751;
  wire n3753;
  wire n3755;
  wire n3757;
  wire n3759;
  wire n3761;
  wire n3763;
  wire n3765;
  wire n3767;
  wire n3769;
  wire n3771;
  wire n3773;
  wire [31:0] n3774;
  wire [31:0] n3775;
  wire [31:0] n3776;
  wire n3778;
  wire [31:0] n3779;
  wire [31:0] n3780;
  wire n3788;
  wire n3791;
  wire n3793;
  wire n3795;
  wire n3797;
  wire n3799;
  wire n3801;
  wire n3803;
  wire n3805;
  wire n3807;
  wire n3809;
  wire n3811;
  wire n3813;
  wire n3815;
  wire n3817;
  wire n3819;
  wire n3821;
  wire n3823;
  wire n3825;
  wire n3827;
  wire n3829;
  wire n3831;
  wire n3833;
  wire n3835;
  wire n3837;
  wire n3839;
  wire n3841;
  wire n3843;
  wire n3845;
  wire n3847;
  wire n3849;
  wire n3851;
  wire [31:0] n3852;
  wire [31:0] n3853;
  wire [31:0] n3855;
  wire [30:0] n3856;
  wire [31:0] n3857;
  wire [31:0] n3858;
  wire n3860;
  wire [31:0] n3861;
  wire n3868;
  wire n3871;
  wire n3873;
  wire n3875;
  wire n3877;
  wire n3879;
  wire n3881;
  wire n3883;
  wire n3885;
  wire n3887;
  wire n3889;
  wire n3891;
  wire n3893;
  wire n3895;
  wire n3897;
  wire n3899;
  wire n3901;
  wire n3903;
  wire n3905;
  wire n3907;
  wire n3909;
  wire n3911;
  wire n3913;
  wire n3915;
  wire n3917;
  wire n3919;
  wire n3921;
  wire n3923;
  wire n3925;
  wire n3927;
  wire n3929;
  wire n3931;
  wire [31:0] n3932;
  wire [5:0] n3933;
  wire [5:0] n3934;
  wire [2:0] n3935;
  wire [30:0] n3936;
  wire n3938;
  wire [31:0] n3939;
  wire n3941;
  wire n3943;
  wire [31:0] n3944;
  wire n3946;
  wire [31:0] n3947;
  wire [31:0] n3949;
  wire n3951;
  wire [31:0] n3952;
  wire n3954;
  wire n3956;
  wire [31:0] n3957;
  wire n3959;
  wire [31:0] n3960;
  wire [31:0] n3962;
  wire n3964;
  wire [31:0] n3965;
  wire [31:0] n3966;
  wire n3967;
  wire n3969;
  wire [4:0] n3970;
  wire n3975;
  wire n3976;
  wire [6:0] n3978;
  wire [31:0] n3979;
  reg [31:0] n3980;
  wire [31:0] n3981;
  reg [31:0] n3982;
  wire n3983;
  reg n3984;
  reg n3986;
  wire n3988;
  wire [2:0] n3989;
  wire [1:0] n3991;
  wire [30:0] n3992;
  wire [4:0] n3993;
  wire n3997;
  wire n3998;
  wire n4000;
  wire [4:0] n4001;
  wire n4005;
  wire n4006;
  wire n4008;
  wire n4011;
  wire n4012;
  wire n4013;
  wire n4014;
  localparam [7:0] n4016 = 8'b00000000;
  wire [7:0] n4020;
  wire n4022;
  wire [5:0] n4023;
  wire [30:0] n4024;
  wire n4026;
  wire [31:0] n4027;
  wire [31:0] n4028;
  wire n4030;
  wire n4032;
  wire n4034;
  wire [2:0] n4035;
  wire [30:0] n4036;
  wire n4038;
  wire n4040;
  wire [2:0] n4041;
  wire [30:0] n4042;
  wire n4044;
  wire n4046;
  wire [4:0] n4047;
  reg n4049;
  wire [2:0] n4051;
  reg n4052;
  reg [7:0] n4054;
  wire n4056;
  wire n4058;
  wire [2:0] n4059;
  wire [30:0] n4060;
  wire n4062;
  wire n4064;
  wire [31:0] n4065;
  wire [31:0] n4066;
  wire [31:0] n4067;
  wire [31:0] n4068;
  wire [5:0] n4069;
  wire [6:0] n4070;
  wire [6:0] n4072;
  wire [6:0] n4073;
  wire [30:0] n4074;
  wire n4076;
  wire [5:0] n4078;
  wire [5:0] n4080;
  wire [5:0] n4081;
  wire n4083;
  wire [31:0] n4084;
  wire [31:0] n4085;
  wire [31:0] n4086;
  wire [31:0] n4087;
  wire [5:0] n4088;
  wire [6:0] n4089;
  wire [6:0] n4091;
  wire [6:0] n4092;
  wire [30:0] n4093;
  wire n4095;
  wire [5:0] n4097;
  wire [5:0] n4099;
  wire [5:0] n4100;
  wire [2:0] n4101;
  wire [30:0] n4102;
  wire [4:0] n4104;
  wire n4109;
  wire n4111;
  wire n4113;
  wire [4:0] n4115;
  wire n4120;
  wire [5:0] n4121;
  wire n4123;
  wire n4125;
  wire n4128;
  wire [6:0] n4129;
  wire [31:0] n4130;
  reg [31:0] n4131;
  wire [31:0] n4132;
  reg [31:0] n4133;
  wire [31:0] n4134;
  reg [31:0] n4135;
  wire [5:0] n4136;
  reg [5:0] n4137;
  wire [31:0] n4138;
  reg [31:0] n4139;
  reg [5:0] n4140;
  reg n4143;
  reg n4147;
  reg n4151;
  reg [4:0] n4153;
  reg [5:0] n4155;
  reg [31:0] n4157;
  wire n4159;
  wire [1:0] n4160;
  wire [30:0] n4161;
  wire n4162;
  wire [5:0] n4163;
  wire [5:0] n4164;
  wire n4165;
  wire n4166;
  wire n4167;
  wire [2:0] n4168;
  wire [30:0] n4169;
  wire n4171;
  wire n4172;
  wire [31:0] n4176;
  wire [31:0] n4177;
  wire [5:0] n4178;
  wire [5:0] n4179;
  wire n4180;
  wire n4181;
  wire n4184;
  wire [31:0] n4185;
  wire [31:0] n4188;
  wire [5:0] n4189;
  wire n4190;
  wire n4191;
  wire n4193;
  wire n4196;
  wire [31:0] n4198;
  wire [31:0] n4199;
  wire [31:0] n4200;
  wire [5:0] n4201;
  wire [5:0] n4202;
  wire n4204;
  wire n4206;
  wire n4208;
  wire [31:0] n4210;
  wire n4212;
  wire n4213;
  wire [5:0] n4214;
  wire [5:0] n4215;
  wire n4216;
  wire n4217;
  wire n4218;
  wire [2:0] n4219;
  wire [30:0] n4220;
  wire n4222;
  wire n4223;
  wire [31:0] n4224;
  wire [31:0] n4226;
  wire [31:0] n4227;
  wire [5:0] n4228;
  wire [5:0] n4229;
  wire n4232;
  wire [31:0] n4233;
  wire [31:0] n4235;
  wire [5:0] n4236;
  wire n4238;
  wire n4241;
  wire [31:0] n4242;
  wire [31:0] n4243;
  wire [5:0] n4244;
  wire [5:0] n4245;
  wire n4247;
  wire n4249;
  wire n4251;
  wire [2:0] n4252;
  wire n4254;
  localparam [7:0] n4256 = 8'b00000000;
  wire n4259;
  wire n4260;
  localparam [7:0] n4262 = 8'b00000000;
  wire n4265;
  wire n4267;
  wire n4268;
  wire n4271;
  wire n4274;
  wire n4276;
  wire n4277;
  wire n4278;
  wire n4279;
  wire [7:0] n4281;
  wire n4282;
  wire n4283;
  wire n4285;
  wire [7:0] n4287;
  wire [7:0] n4289;
  wire n4291;
  wire [2:0] n4292;
  wire [31:0] n4293;
  reg [31:0] n4294;
  wire [31:0] n4295;
  reg [31:0] n4296;
  wire [5:0] n4297;
  reg [5:0] n4298;
  wire [5:0] n4299;
  reg [5:0] n4300;
  wire n4301;
  reg n4302;
  wire n4303;
  reg n4304;
  reg n4306;
  reg [7:0] n4308;
  reg [7:0] n4310;
  reg n4312;
  reg n4314;
  reg [31:0] n4316;
  wire n4319;
  wire [2:0] n4320;
  wire [1:0] n4322;
  wire [2:0] n4324;
  wire [30:0] n4327;
  wire [31:0] n4328;
  wire [31:0] n4329;
  wire [31:0] n4330;
  wire [31:0] n4331;
  wire n4337;
  wire n4339;
  wire n4341;
  wire n4344;
  wire n4346;
  wire n4348;
  wire n4350;
  wire [6:0] n4351;
  reg [31:0] n4352;
  wire [31:0] n4353;
  wire n4355;
  wire n4357;
  wire n4359;
  wire [31:0] n4360;
  wire n4362;
  wire [31:0] n4363;
  wire n4365;
  wire [31:0] n4366;
  wire n4368;
  wire [5:0] n4369;
  wire [31:0] n4370;
  wire n4372;
  wire [31:0] n4373;
  wire n4375;
  wire [31:0] n4376;
  wire n4378;
  wire [19:0] n4379;
  wire [31:0] n4380;
  wire [6:0] n4381;
  reg [31:0] n4383;
  wire n4385;
  wire [31:0] n4386;
  wire n4388;
  wire [31:0] n4389;
  wire n4391;
  wire [31:0] n4392;
  wire n4393;
  wire n4395;
  wire [2:0] n4397;
  wire n4398;
  reg n4399;
  reg [31:0] n4400;
  wire [4:0] n4402;
  wire [5:0] n4403;
  wire n4408;
  wire n4410;
  wire n4412;
  wire n4414;
  wire [5:0] n4415;
  wire n4417;
  wire n4420;
  wire n4423;
  wire [19:0] n4424;
  wire [6:0] n4426;
  wire [31:0] n4427;
  reg [31:0] n4428;
  wire [31:0] n4429;
  reg [31:0] n4430;
  wire [31:0] n4431;
  reg [31:0] n4432;
  wire [31:0] n4433;
  reg [31:0] n4434;
  wire [5:0] n4435;
  reg [5:0] n4436;
  wire [5:0] n4437;
  reg [5:0] n4438;
  wire [31:0] n4439;
  reg [31:0] n4440;
  wire [19:0] n4441;
  reg [19:0] n4442;
  wire [19:0] n4443;
  reg [19:0] n4444;
  reg [5:0] n4445;
  reg n4448;
  reg n4451;
  reg [4:0] n4453;
  reg [5:0] n4455;
  reg [31:0] n4457;
  wire n4459;
  wire [5:0] n4460;
  wire [31:0] n4461;
  wire [2:0] n4462;
  wire [30:0] n4463;
  wire [4:0] n4465;
  wire [2:0] n4466;
  wire [5:0] n4470;
  wire n4472;
  wire n4474;
  wire n4476;
  wire [4:0] n4478;
  wire [2:0] n4479;
  wire [5:0] n4483;
  wire n4485;
  wire [19:0] n4486;
  wire n4489;
  wire [5:0] n4490;
  wire n4493;
  wire [1:0] n4494;
  wire n4497;
  wire n4498;
  wire [6:0] n4499;
  wire [31:0] n4500;
  reg [31:0] n4501;
  wire [31:0] n4502;
  reg [31:0] n4503;
  wire [19:0] n4504;
  reg [19:0] n4505;
  wire [19:0] n4506;
  reg [19:0] n4507;
  wire n4508;
  reg n4509;
  wire [5:0] n4510;
  reg [5:0] n4511;
  wire [1:0] n4512;
  reg [1:0] n4513;
  reg n4514;
  reg n4518;
  reg n4522;
  reg [4:0] n4524;
  reg [5:0] n4526;
  reg [31:0] n4528;
  wire n4530;
  wire [2:0] n4531;
  wire [30:0] n4532;
  wire n4534;
  wire n4535;
  wire [31:0] n4567;
  wire [31:0] n4568;
  wire [6:0] n4569;
  wire [31:0] n4570;
  reg [31:0] n4571;
  wire [31:0] n4572;
  reg [31:0] n4573;
  wire [31:0] n4574;
  reg [31:0] n4575;
  wire [31:0] n4576;
  reg [31:0] n4577;
  wire [5:0] n4578;
  reg [5:0] n4579;
  wire [5:0] n4580;
  reg [5:0] n4581;
  wire [31:0] n4582;
  reg [31:0] n4583;
  wire [19:0] n4584;
  reg [19:0] n4585;
  wire [19:0] n4586;
  reg [19:0] n4587;
  wire n4588;
  reg n4589;
  wire n4590;
  reg n4591;
  reg [31:0] n4592;
  wire [5:0] n4593;
  reg [5:0] n4594;
  wire [1:0] n4595;
  reg [1:0] n4596;
  reg n4597;
  reg [5:0] n4598;
  reg n4600;
  reg n4603;
  reg [7:0] n4610;
  reg [7:0] n4612;
  reg n4614;
  reg n4616;
  reg [31:0] n4618;
  reg n4625;
  reg n4628;
  reg [4:0] n4630;
  reg [5:0] n4632;
  reg [31:0] n4634;
  wire [30:0] n4636;
  wire [31:0] n4642;
  wire n4644;
  wire [31:0] n4645;
  wire n4647;
  wire [31:0] n4649;
  wire [31:0] n4651;
  wire [31:0] n4653;
  wire [31:0] n4655;
  wire [30:0] n4657;
  wire [30:0] n4660;
  wire [31:0] n4666;
  wire n4668;
  wire [31:0] n4669;
  wire n4671;
  wire [31:0] n4673;
  wire [31:0] n4675;
  wire [31:0] n4677;
  wire [31:0] n4679;
  wire [31:0] n4681;
  wire [30:0] n4682;
  wire [30:0] n4685;
  wire [31:0] n4691;
  wire n4693;
  wire [31:0] n4694;
  wire n4696;
  wire [31:0] n4698;
  wire [31:0] n4700;
  wire [31:0] n4702;
  wire [31:0] n4704;
  wire [30:0] n4706;
  wire [31:0] n4708;
  wire [31:0] n4709;
  wire [30:0] n4711;
  wire [31:0] n4717;
  wire n4719;
  wire [31:0] n4720;
  wire n4722;
  wire [31:0] n4724;
  wire [31:0] n4726;
  wire [31:0] n4728;
  wire [31:0] n4730;
  wire [31:0] n4732;
  wire [30:0] n4733;
  wire [31:0] n4735;
  wire [30:0] n4737;
  wire [31:0] n4743;
  wire n4745;
  wire [31:0] n4746;
  wire n4748;
  wire [31:0] n4750;
  wire [31:0] n4752;
  wire [31:0] n4754;
  wire [31:0] n4756;
  wire [30:0] n4758;
  wire [31:0] n4760;
  wire [31:0] n4761;
  wire [31:0] n4762;
  wire [31:0] n4764;
  wire [31:0] n4766;
  wire [31:0] n4767;
  wire [31:0] n4768;
  wire [31:0] n4770;
  wire [31:0] n4772;
  wire [19:0] n4773;
  wire [30:0] n4774;
  wire n4776;
  wire [19:0] n4777;
  wire [19:0] n4779;
  wire [19:0] n4780;
  wire [19:0] n4782;
  wire [19:0] n4783;
  wire n4784;
  wire [5:0] n4788;
  wire [5:0] n4789;
  wire n4790;
  wire [5:0] n4791;
  wire [5:0] n4793;
  wire [5:0] n4794;
  wire [5:0] n4795;
  wire [20:0] n4796;
  wire [5:0] n4797;
  wire [5:0] n4798;
  wire [20:0] n4799;
  wire [20:0] n4800;
  wire n4801;
  wire n4803;
  wire [20:0] n4804;
  wire [20:0] n4805;
  wire n4806;
  wire [5:0] n4808;
  wire [5:0] n4809;
  wire n4810;
  wire [5:0] n4811;
  wire [5:0] n4812;
  wire [5:0] n4814;
  wire [5:0] n4815;
  wire [5:0] n4816;
  wire [5:0] n4817;
  wire [19:0] n4818;
  wire [19:0] n4819;
  wire n4820;
  wire n4821;
  wire [3:0] n4822;
  wire [3:0] n4823;
  wire n4824;
  wire [263:0] n4825;
  wire [218:0] n4826;
  wire [218:0] n4827;
  wire [218:0] n4828;
  wire [3:0] n4829;
  wire [3:0] n4830;
  wire [40:0] n4831;
  wire n4832;
  wire [40:0] n4833;
  wire [40:0] n4834;
  wire n4835;
  wire [31:0] n4851;
  wire [31:0] n4853;
  wire [31:0] n4855;
  wire [31:0] n4857;
  wire [7:0] n4859;
  wire [7:0] n4861;
  wire n4863;
  wire n4865;
  wire [31:0] n4867;
  wire [263:0] n4889;
  wire [263:0] n4890;
  wire [263:0] n4891;
  wire n4892;
  wire [31:0] n4908;
  wire [31:0] n4911;
  wire [31:0] n4914;
  wire [31:0] n4917;
  wire [7:0] n4920;
  wire [7:0] n4923;
  wire n4926;
  wire n4929;
  wire [31:0] n4932;
  wire [31:0] n4960;
  wire [2:0] n4961;
  wire [2:0] n4963;
  wire [31:0] n4964;
  wire [31:0] n4965;
  wire [2:0] n4966;
  wire [2:0] n4967;
  wire [31:0] n4969;
  wire [2:0] n4970;
  wire [63:0] n4971;
  wire [430:0] n4972;
  wire [2:0] n4973;
  wire [30:0] n4974;
  wire n4976;
  wire n4977;
  wire [430:0] n4978;
  wire [2:0] n4979;
  wire n4981;
  wire n4983;
  wire [63:0] n4985;
  wire [430:0] n4987;
  wire [2:0] n4988;
  wire [2:0] n4990;
  wire [63:0] n4991;
  wire [63:0] n4992;
  wire [2:0] n4993;
  wire [2:0] n4994;
  wire [30:0] n4995;
  wire n4997;
  wire n4998;
  wire [31:0] n4999;
  wire [2:0] n5000;
  wire [2:0] n5002;
  wire [31:0] n5003;
  wire [31:0] n5004;
  wire [2:0] n5005;
  wire [31:0] n5006;
  wire [430:0] n5007;
  wire [2:0] n5008;
  wire n5010;
  wire n5012;
  wire [63:0] n5014;
  wire [430:0] n5016;
  wire [2:0] n5017;
  wire [2:0] n5019;
  wire [63:0] n5020;
  wire [63:0] n5021;
  wire [2:0] n5022;
  localparam [430:0] n5023 = 431'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  wire [63:0] n5025;
  wire [290:0] n5027;
  wire [2:0] n5028;
  wire [63:0] n5031;
  wire [2:0] n5032;
  wire [430:0] n5033;
  wire [430:0] n5034;
  wire [430:0] n5035;
  wire n5046;
  wire [430:0] n5048;
  reg [430:0] n5051;
  wire n5052;
  wire n5053;
  wire n5054;
  wire n5055;
  wire n5056;
  wire n5057;
  wire n5058;
  wire n5059;
  wire n5060;
  wire n5061;
  wire n5062;
  wire n5063;
  wire n5064;
  wire n5065;
  wire n5066;
  wire n5067;
  wire n5068;
  wire n5069;
  wire n5070;
  wire n5071;
  wire n5072;
  wire [3:0] n5073;
  wire [31:0] n5074;
  wire [4:0] n5076;
  wire [31:0] n5077;
  wire [31:0] n5078;
  wire [31:0] n5079;
  wire [4:0] n5081;
  wire [31:0] n5082;
  wire [31:0] n5083;
  wire [31:0] n5084;
  wire [4:0] n5086;
  wire [31:0] n5087;
  wire [31:0] n5088;
  wire n5089;
  wire n5090;
  wire n5091;
  wire n5092;
  wire n5093;
  wire n5094;
  wire n5095;
  wire n5096;
  wire n5097;
  wire n5098;
  wire n5099;
  wire n5100;
  wire n5101;
  wire n5102;
  wire n5103;
  wire n5104;
  wire n5105;
  wire n5106;
  wire n5107;
  wire n5108;
  wire n5109;
  wire n5110;
  wire n5111;
  wire n5112;
  wire n5113;
  wire n5114;
  wire n5115;
  wire n5116;
  wire n5117;
  wire n5118;
  wire n5119;
  wire n5120;
  wire n5121;
  wire n5122;
  wire n5123;
  wire n5124;
  wire n5125;
  wire n5126;
  wire [7:0] n5127;
  wire n5128;
  wire n5129;
  wire n5130;
  wire n5131;
  wire n5132;
  wire n5133;
  wire n5134;
  wire n5135;
  wire n5136;
  wire n5137;
  wire n5138;
  wire n5139;
  wire n5140;
  wire n5141;
  wire n5142;
  wire n5143;
  wire n5144;
  wire n5145;
  wire n5146;
  wire n5147;
  wire n5148;
  wire n5149;
  wire n5150;
  wire n5151;
  wire n5152;
  wire n5153;
  wire n5154;
  wire n5155;
  wire n5156;
  wire n5157;
  wire n5158;
  wire n5159;
  wire n5160;
  wire n5161;
  wire [7:0] n5162;
  wire n5163;
  wire n5164;
  wire n5165;
  wire n5166;
  wire n5167;
  wire n5168;
  wire n5169;
  wire n5170;
  wire n5171;
  wire n5172;
  wire n5173;
  wire n5174;
  wire n5175;
  wire n5176;
  wire n5177;
  wire n5178;
  wire n5179;
  wire n5180;
  wire n5181;
  wire n5182;
  wire n5183;
  wire n5184;
  wire n5185;
  wire n5186;
  wire n5187;
  wire n5188;
  wire n5189;
  wire n5190;
  wire n5191;
  wire n5192;
  wire n5193;
  wire n5194;
  wire n5195;
  wire n5196;
  wire [7:0] n5197;
  wire n5198;
  wire [31:0] n5199;
  wire [4:0] n5201;
  wire [31:0] n5202;
  wire [31:0] n5203;
  wire [31:0] n5204;
  wire [4:0] n5206;
  wire [31:0] n5207;
  wire [31:0] n5208;
  wire [31:0] n5209;
  wire [4:0] n5211;
  wire [31:0] n5212;
  wire [31:0] n5213;
  wire [31:0] n5214;
  wire [4:0] n5216;
  wire [31:0] n5217;
  wire [31:0] n5218;
  wire [31:0] n5219;
  wire [4:0] n5221;
  wire [31:0] n5222;
  wire [31:0] n5223;
  wire n5224;
  wire n5225;
  wire [31:0] n5226;
  wire [31:0] n5227;
  wire [31:0] n5228;
  wire [31:0] n5229;
  wire [63:0] n5230;
  wire n5231;
  wire n5232;
  wire [31:0] n5233;
  wire [31:0] n5234;
  wire [31:0] n5235;
  wire [31:0] n5236;
  wire [63:0] n5237;
  assign pc_out = n3340; //(module output)
  assign out_mask = n4908; //(module output)
  assign out_val = n4911; //(module output)
  assign dir_mask = n4914; //(module output)
  assign dir_val = n4917; //(module output)
  assign irq_set = n4920; //(module output)
  assign irq_clr = n4923; //(module output)
  assign tx_level = n3343; //(module output)
  assign rx_data = n3345; //(module output)
  assign rx_level = n3344; //(module output)
  assign pc_dbg = n3341; //(module output)
  assign f_dbg = n3342; //(module output)
  /*# engine.vhdl:11:8 */
  assign n3327 = {\cfg[nco_inc] , \cfg[pull_thresh] , \cfg[push_thresh] , \cfg[wrap_bottom] , \cfg[wrap_top] , \cfg[pair] , \cfg[out_right] , \cfg[in_right] , \cfg[side_opt] , \cfg[side_n] , \cfg[set_count] , \cfg[out_count] , \cfg[jmp_pin] , \cfg[side_base] , \cfg[set_base] , \cfg[out_base] , \cfg[in_base] };
  /*# engine.vhdl:73:12 */
  assign r = n5051; // (signal)
  /*# engine.vhdl:73:15 */
  assign rin = n5035; // (signal)
  /*# engine.vhdl:99:17 */
  assign n3340 = r[5:0]; // extract
  /*# engine.vhdl:100:17 */
  assign n3341 = r[5:0]; // extract
  /*# engine.vhdl:101:17 */
  assign n3342 = r[218]; // extract
  /*# engine.vhdl:102:19 */
  assign n3343 = r[427:425]; // extract
  /*# engine.vhdl:103:19 */
  assign n3344 = r[430:428]; // extract
  /*# engine.vhdl:104:21 */
  assign n3345 = r[424:393]; // extract
  /*# engine.vhdl:178:21 */
  assign n3396 = r[296]; // extract
  /*# engine.vhdl:179:21 */
  assign n3397 = r[295:264]; // extract
  /*# engine.vhdl:180:31 */
  assign n3398 = r[296]; // extract
  /*# engine.vhdl:180:40 */
  assign n3399 = ~n3398;
  /*# engine.vhdl:180:25 */
  assign n3400 = n3399 & enable;
  /*# engine.vhdl:180:52 */
  assign n3401 = r[261:256]; // extract
  /*# engine.vhdl:180:58 */
  assign n3402 = {25'b0, n3401};  // uext
  /*# engine.vhdl:180:58 */
  assign n3404 = $unsigned(n3402) < $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:180:46 */
  assign n3405 = n3404 & n3400;
  /*# engine.vhdl:181:36 */
  assign n3406 = r[260:256]; // extract
  /*# engine.vhdl:182:23 */
  assign n3412 = n5052 != n5053;
  /*# engine.vhdl:183:41 */
  assign n3415 = r[262]; // extract
  /*# engine.vhdl:183:31 */
  assign n3416 = n3415 & n5054;
  /*# engine.vhdl:183:63 */
  assign n3419 = ~n5055;
  /*# engine.vhdl:183:79 */
  assign n3420 = r[263]; // extract
  /*# engine.vhdl:183:69 */
  assign n3421 = n3420 & n3419;
  /*# engine.vhdl:183:52 */
  assign n3422 = n3416 | n3421;
  /*# engine.vhdl:182:34 */
  assign n3423 = n3422 & n3412;
  /*# engine.vhdl:185:32 */
  assign n3425 = tb24 - 32'b00000000000000000000000100000000;
  /*# engine.vhdl:180:9 */
  assign n3427 = n3430 ? 1'b1 : n3396;
  /*# engine.vhdl:180:9 */
  assign n3428 = n3431 ? n3425 : n3397;
  /*# engine.vhdl:180:9 */
  assign n3430 = n3423 & n3405;
  /*# engine.vhdl:180:9 */
  assign n3431 = n3423 & n3405;
  /*# engine.vhdl:194:16 */
  assign n3435 = n3327[95:64]; // extract
  /*# engine.vhdl:194:24 */
  assign n3437 = n3435 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:194:29 */
  assign n3438 = enable & n3437;
  /*# engine.vhdl:195:31 */
  assign n3439 = r[255:224]; // extract
  /*# engine.vhdl:195:27 */
  assign n3441 = {1'b0, n3439};
  /*# engine.vhdl:195:49 */
  assign n3442 = n3327[95:64]; // extract
  /*# engine.vhdl:195:43 */
  assign n3444 = {1'b0, n3442};
  /*# engine.vhdl:195:36 */
  assign n3445 = n3441 + n3444;
  /*# engine.vhdl:196:27 */
  assign n3446 = n3445[32]; // extract
  /*# engine.vhdl:197:27 */
  assign n3447 = n3445[31:0]; // extract
  /*# engine.vhdl:107:18 */
  assign n3448 = r[255:224]; // extract
  /*# engine.vhdl:194:9 */
  assign n3449 = n3438 ? n3447 : n3448;
  /*# engine.vhdl:107:18 */
  assign n3450 = r[263:256]; // extract
  /*# engine.vhdl:107:18 */
  assign n3451 = r[223:0]; // extract
  /*# engine.vhdl:194:9 */
  assign n3453 = n3438 ? n3446 : 1'b0;
  /*# engine.vhdl:200:41 */
  assign n3456 = instr[15:13]; // extract
  /*# engine.vhdl:201:30 */
  assign n3458 = instr[12:9]; // extract
  /*# engine.vhdl:205:18 */
  assign n3460 = r[222:219]; // extract
  /*# engine.vhdl:205:24 */
  assign n3461 = {27'b0, n3460};  // uext
  /*# engine.vhdl:205:24 */
  assign n3463 = n3461 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:206:30 */
  assign n3464 = r[222:219]; // extract
  /*# engine.vhdl:206:36 */
  assign n3466 = n3464 - 4'b0001;
  /*# engine.vhdl:209:43 */
  assign n3467 = n3327[35:34]; // extract
  /*# engine.vhdl:209:17 */
  assign n3469 = {1'b0, n3467};  // uext
  /*# engine.vhdl:210:24 */
  assign n3470 = n3327[36]; // extract
  /*# engine.vhdl:211:40 */
  assign n3471 = {29'b0, n3469};  // uext
  /*# engine.vhdl:211:40 */
  assign n3473 = n3471 + 32'b00000000000000000000000000000001;
  /*# engine.vhdl:211:21 */
  assign n3474 = n3473[2:0];  // trunc
  /*# engine.vhdl:210:17 */
  assign n3475 = n3470 ? n3474 : n3469;
  /*# engine.vhdl:213:66 */
  assign n3476 = {28'b0, n3475};  // uext
  /*# engine.vhdl:213:34 */
  assign n3478 = 4'b1111 >> n3476;
  /*# engine.vhdl:213:30 */
  assign n3479 = n3458 & n3478;
  /*# engine.vhdl:214:45 */
  assign n3480 = {29'b0, n3475};  // uext
  /*# engine.vhdl:214:45 */
  assign n3482 = 32'b00000000000000000000000000000100 - n3480;
  /*# engine.vhdl:214:43 */
  assign n3483 = n3482[30:0];  // trunc
  /*# engine.vhdl:214:28 */
  assign n3484 = n3458 >> n3483;
  /*# engine.vhdl:215:36 */
  assign n3485 = {29'b0, n3475};  // uext
  /*# engine.vhdl:215:36 */
  assign n3487 = n3485 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:216:24 */
  assign n3488 = n3327[36]; // extract
  /*# engine.vhdl:216:51 */
  assign n3489 = {29'b0, n3475};  // uext
  /*# engine.vhdl:216:51 */
  assign n3491 = n3489 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:216:39 */
  assign n3492 = n3491 & n3488;
  /*# engine.vhdl:217:54 */
  assign n3493 = n3327[35:34]; // extract
  /*# engine.vhdl:218:43 */
  assign n3497 = n3327[35:34]; // extract
  /*# engine.vhdl:216:17 */
  assign n3502 = n3492 ? n5056 : n3487;
  /*# engine.vhdl:216:17 */
  assign n3503 = n3492 ? n5073 : n3484;
  /*# engine.vhdl:220:36 */
  assign n3504 = n3327[35:34]; // extract
  /*# engine.vhdl:220:43 */
  assign n3505 = {29'b0, n3504};  // uext
  /*# engine.vhdl:220:43 */
  assign n3507 = n3505 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:220:28 */
  assign n3508 = n3507 & n3502;
  /*# engine.vhdl:221:37 */
  assign n3510 = n3327[19:15]; // extract
  /*# engine.vhdl:221:63 */
  assign n3511 = n3327[35:34]; // extract
  /*# engine.vhdl:221:48 */
  assign n3512 = {29'b0, n3511};  // uext
  /*# engine.vhdl:88:18 */
  assign n3519 = {1'b0, n3512};  // uext
  /*# engine.vhdl:88:18 */
  assign n3521 = $signed(n3519) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n3522 = {1'b0, n3512};  // uext
  /*# engine.vhdl:90:21 */
  assign n3524 = $signed(n3522) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n3526 = 32'b00000000000000000000000000000001 << n3512;
  /*# engine.vhdl:91:56 */
  assign n3528 = n3526 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n3530 = n3524 ? n3528 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n3532 = n3521 ? 32'b11111111111111111111111111111111 : n3530;
  /*# engine.vhdl:94:35 */
  assign n3534 = {26'b0, n3510};  // uext
  /*# engine.vhdl:222:37 */
  assign n3537 = n3327[19:15]; // extract
  /*# engine.vhdl:222:63 */
  assign n3538 = n3327[35:34]; // extract
  /*# engine.vhdl:222:48 */
  assign n3539 = {29'b0, n3538};  // uext
  /*# engine.vhdl:222:72 */
  assign n3540 = {28'b0, n3503};  // uext
  /*# engine.vhdl:88:18 */
  assign n3546 = {1'b0, n3539};  // uext
  /*# engine.vhdl:88:18 */
  assign n3548 = $signed(n3546) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n3549 = {1'b0, n3539};  // uext
  /*# engine.vhdl:90:21 */
  assign n3551 = $signed(n3549) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n3553 = 32'b00000000000000000000000000000001 << n3539;
  /*# engine.vhdl:91:56 */
  assign n3555 = n3553 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n3557 = n3551 ? n3555 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n3559 = n3548 ? 32'b11111111111111111111111111111111 : n3557;
  /*# engine.vhdl:96:30 */
  assign n3561 = n3540 & n3559;
  /*# engine.vhdl:96:37 */
  assign n3562 = {26'b0, n3537};  // uext
  /*# engine.vhdl:220:17 */
  assign n3565 = n3508 ? n5078 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:220:17 */
  assign n3567 = n3508 ? n5083 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:225:59 */
  assign n3568 = n3327[4:0]; // extract
  /*# engine.vhdl:225:44 */
  assign n3569 = {26'b0, n3568};  // uext
  /*# engine.vhdl:230:38 */
  assign n3571 = instr[4:0]; // extract
  /*# engine.vhdl:230:51 */
  assign n3572 = {26'b0, n3571};  // uext
  /*# engine.vhdl:230:51 */
  assign n3574 = n3572 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:230:30 */
  assign n3576 = n3574 ? 6'b100000 : n3579;
  /*# engine.vhdl:230:74 */
  assign n3577 = instr[4:0]; // extract
  /*# engine.vhdl:230:55 */
  assign n3579 = {1'b0, n3577};  // uext
  /*# engine.vhdl:231:52 */
  assign n3580 = {26'b0, n3576};  // uext
  /*# engine.vhdl:231:52 */
  assign n3582 = n3580 == 32'b00000000000000000000000000100000;
  /*# engine.vhdl:231:43 */
  assign n3584 = n3582 ? 32'b11111111111111111111111111111111 : n3589;
  /*# engine.vhdl:231:93 */
  assign n3585 = {25'b0, n3576};  // uext
  /*# engine.vhdl:231:62 */
  assign n3587 = 32'b00000000000000000000000000000001 << n3585;
  /*# engine.vhdl:231:98 */
  assign n3589 = n3587 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:232:49 */
  assign n3591 = instr[8:6]; // extract
  /*# engine.vhdl:232:35 */
  assign n3592 = {28'b0, n3591};  // uext
  /*# engine.vhdl:232:71 */
  assign n3593 = r[37:6]; // extract
  /*# engine.vhdl:232:76 */
  assign n3594 = r[69:38]; // extract
  /*# engine.vhdl:232:87 */
  assign n3595 = r[101:70]; // extract
  /*# engine.vhdl:232:94 */
  assign n3596 = r[133:102]; // extract
  /*# engine.vhdl:157:17 */
  assign n3602 = n3592 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:158:17 */
  assign n3604 = n3592 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:159:17 */
  assign n3606 = n3592 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:160:17 */
  assign n3609 = n3592 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:161:17 */
  assign n3611 = n3592 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:162:17 */
  assign n3613 = n3592 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:163:17 */
  assign n3615 = n3592 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:156:13 */
  assign n3616 = {n3615, n3613, n3611, n3609, n3606, n3604, n3602};
  /*# engine.vhdl:156:13 */
  always @*
    case (n3616)
      7'b1000000: n3617 = n3595;
      7'b0100000: n3617 = tb24;
      7'b0010000: n3617 = n3428;
      7'b0001000: n3617 = 32'b00000000000000000000000000000000;
      7'b0000100: n3617 = n3594;
      7'b0000010: n3617 = n3593;
      7'b0000001: n3617 = n5088;
      default: n3617 = n3596;
    endcase
  /*# engine.vhdl:233:48 */
  assign n3618 = {29'b0, n3456};  // uext
  /*# engine.vhdl:233:48 */
  assign n3620 = n3618 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:233:31 */
  assign n3621 = n3327[37]; // extract
  /*# engine.vhdl:233:40 */
  assign n3622 = n3620 ? n3621 : n3623;
  /*# engine.vhdl:233:61 */
  assign n3623 = n3327[38]; // extract
  /*# engine.vhdl:234:41 */
  assign n3624 = {29'b0, n3456};  // uext
  /*# engine.vhdl:234:41 */
  assign n3626 = n3624 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:234:29 */
  assign n3627 = r[101:70]; // extract
  /*# engine.vhdl:234:33 */
  assign n3628 = n3626 ? n3627 : n3629;
  /*# engine.vhdl:234:52 */
  assign n3629 = r[133:102]; // extract
  /*# engine.vhdl:79:22 */
  assign n3636 = n3628[31]; // extract
  /*# engine.vhdl:79:22 */
  assign n3639 = n3628[30]; // extract
  /*# engine.vhdl:79:22 */
  assign n3641 = n3628[29]; // extract
  /*# engine.vhdl:79:22 */
  assign n3643 = n3628[28]; // extract
  /*# engine.vhdl:79:22 */
  assign n3645 = n3628[27]; // extract
  /*# engine.vhdl:79:22 */
  assign n3647 = n3628[26]; // extract
  /*# engine.vhdl:79:22 */
  assign n3649 = n3628[25]; // extract
  /*# engine.vhdl:79:22 */
  assign n3651 = n3628[24]; // extract
  /*# engine.vhdl:79:22 */
  assign n3653 = n3628[23]; // extract
  /*# engine.vhdl:79:22 */
  assign n3655 = n3628[22]; // extract
  /*# engine.vhdl:79:22 */
  assign n3657 = n3628[21]; // extract
  /*# engine.vhdl:79:22 */
  assign n3659 = n3628[20]; // extract
  /*# engine.vhdl:79:22 */
  assign n3661 = n3628[19]; // extract
  /*# engine.vhdl:79:22 */
  assign n3663 = n3628[18]; // extract
  /*# engine.vhdl:79:22 */
  assign n3665 = n3628[17]; // extract
  /*# engine.vhdl:79:22 */
  assign n3667 = n3628[16]; // extract
  /*# engine.vhdl:79:22 */
  assign n3669 = n3628[15]; // extract
  /*# engine.vhdl:79:22 */
  assign n3671 = n3628[14]; // extract
  /*# engine.vhdl:79:22 */
  assign n3673 = n3628[13]; // extract
  /*# engine.vhdl:79:22 */
  assign n3675 = n3628[12]; // extract
  /*# engine.vhdl:79:22 */
  assign n3677 = n3628[11]; // extract
  /*# engine.vhdl:79:22 */
  assign n3679 = n3628[10]; // extract
  /*# engine.vhdl:79:22 */
  assign n3681 = n3628[9]; // extract
  /*# engine.vhdl:79:22 */
  assign n3683 = n3628[8]; // extract
  /*# engine.vhdl:79:22 */
  assign n3685 = n3628[7]; // extract
  /*# engine.vhdl:79:22 */
  assign n3687 = n3628[6]; // extract
  /*# engine.vhdl:79:22 */
  assign n3689 = n3628[5]; // extract
  /*# engine.vhdl:79:22 */
  assign n3691 = n3628[4]; // extract
  /*# engine.vhdl:79:22 */
  assign n3693 = n3628[3]; // extract
  /*# engine.vhdl:79:22 */
  assign n3695 = n3628[2]; // extract
  /*# engine.vhdl:79:22 */
  assign n3697 = n3628[1]; // extract
  /*# engine.vhdl:79:22 */
  assign n3699 = n3628[0]; // extract
  /*# engine.vhdl:76:18 */
  assign n3700 = {n3699, n3697, n3695, n3693, n3691, n3689, n3687, n3685, n3683, n3681, n3679, n3677, n3675, n3673, n3671, n3669, n3667, n3665, n3663, n3661, n3659, n3657, n3655, n3653, n3651, n3649, n3647, n3645, n3643, n3641, n3639, n3636};
  /*# engine.vhdl:235:37 */
  assign n3701 = n3622 ? n3700 : n3628;
  /*# engine.vhdl:236:44 */
  assign n3702 = {25'b0, n3576};  // uext
  /*# engine.vhdl:236:27 */
  assign n3703 = n3701 << n3702;
  /*# engine.vhdl:79:22 */
  assign n3710 = n3703[31]; // extract
  /*# engine.vhdl:79:22 */
  assign n3713 = n3703[30]; // extract
  /*# engine.vhdl:79:22 */
  assign n3715 = n3703[29]; // extract
  /*# engine.vhdl:79:22 */
  assign n3717 = n3703[28]; // extract
  /*# engine.vhdl:79:22 */
  assign n3719 = n3703[27]; // extract
  /*# engine.vhdl:79:22 */
  assign n3721 = n3703[26]; // extract
  /*# engine.vhdl:79:22 */
  assign n3723 = n3703[25]; // extract
  /*# engine.vhdl:79:22 */
  assign n3725 = n3703[24]; // extract
  /*# engine.vhdl:79:22 */
  assign n3727 = n3703[23]; // extract
  /*# engine.vhdl:79:22 */
  assign n3729 = n3703[22]; // extract
  /*# engine.vhdl:79:22 */
  assign n3731 = n3703[21]; // extract
  /*# engine.vhdl:79:22 */
  assign n3733 = n3703[20]; // extract
  /*# engine.vhdl:79:22 */
  assign n3735 = n3703[19]; // extract
  /*# engine.vhdl:79:22 */
  assign n3737 = n3703[18]; // extract
  /*# engine.vhdl:79:22 */
  assign n3739 = n3703[17]; // extract
  /*# engine.vhdl:79:22 */
  assign n3741 = n3703[16]; // extract
  /*# engine.vhdl:79:22 */
  assign n3743 = n3703[15]; // extract
  /*# engine.vhdl:79:22 */
  assign n3745 = n3703[14]; // extract
  /*# engine.vhdl:79:22 */
  assign n3747 = n3703[13]; // extract
  /*# engine.vhdl:79:22 */
  assign n3749 = n3703[12]; // extract
  /*# engine.vhdl:79:22 */
  assign n3751 = n3703[11]; // extract
  /*# engine.vhdl:79:22 */
  assign n3753 = n3703[10]; // extract
  /*# engine.vhdl:79:22 */
  assign n3755 = n3703[9]; // extract
  /*# engine.vhdl:79:22 */
  assign n3757 = n3703[8]; // extract
  /*# engine.vhdl:79:22 */
  assign n3759 = n3703[7]; // extract
  /*# engine.vhdl:79:22 */
  assign n3761 = n3703[6]; // extract
  /*# engine.vhdl:79:22 */
  assign n3763 = n3703[5]; // extract
  /*# engine.vhdl:79:22 */
  assign n3765 = n3703[4]; // extract
  /*# engine.vhdl:79:22 */
  assign n3767 = n3703[3]; // extract
  /*# engine.vhdl:79:22 */
  assign n3769 = n3703[2]; // extract
  /*# engine.vhdl:79:22 */
  assign n3771 = n3703[1]; // extract
  /*# engine.vhdl:79:22 */
  assign n3773 = n3703[0]; // extract
  /*# engine.vhdl:76:18 */
  assign n3774 = {n3773, n3771, n3769, n3767, n3765, n3763, n3761, n3759, n3757, n3755, n3753, n3751, n3749, n3747, n3745, n3743, n3741, n3739, n3737, n3735, n3733, n3731, n3729, n3727, n3725, n3723, n3721, n3719, n3717, n3715, n3713, n3710};
  /*# engine.vhdl:237:37 */
  assign n3775 = n3622 ? n3774 : n3703;
  /*# engine.vhdl:238:52 */
  assign n3776 = {29'b0, n3456};  // uext
  /*# engine.vhdl:238:52 */
  assign n3778 = n3776 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:238:35 */
  assign n3779 = n3617 & n3584;
  /*# engine.vhdl:238:44 */
  assign n3780 = n3778 ? n3779 : n3852;
  /*# engine.vhdl:79:22 */
  assign n3788 = r[133]; // extract
  /*# engine.vhdl:79:22 */
  assign n3791 = r[132]; // extract
  /*# engine.vhdl:79:22 */
  assign n3793 = r[131]; // extract
  /*# engine.vhdl:79:22 */
  assign n3795 = r[130]; // extract
  /*# engine.vhdl:79:22 */
  assign n3797 = r[129]; // extract
  /*# engine.vhdl:79:22 */
  assign n3799 = r[128]; // extract
  /*# engine.vhdl:79:22 */
  assign n3801 = r[127]; // extract
  /*# engine.vhdl:79:22 */
  assign n3803 = r[126]; // extract
  /*# engine.vhdl:79:22 */
  assign n3805 = r[125]; // extract
  /*# engine.vhdl:79:22 */
  assign n3807 = r[124]; // extract
  /*# engine.vhdl:79:22 */
  assign n3809 = r[123]; // extract
  /*# engine.vhdl:79:22 */
  assign n3811 = r[122]; // extract
  /*# engine.vhdl:79:22 */
  assign n3813 = r[121]; // extract
  /*# engine.vhdl:79:22 */
  assign n3815 = r[120]; // extract
  /*# engine.vhdl:79:22 */
  assign n3817 = r[119]; // extract
  /*# engine.vhdl:79:22 */
  assign n3819 = r[118]; // extract
  /*# engine.vhdl:79:22 */
  assign n3821 = r[117]; // extract
  /*# engine.vhdl:79:22 */
  assign n3823 = r[116]; // extract
  /*# engine.vhdl:79:22 */
  assign n3825 = r[115]; // extract
  /*# engine.vhdl:79:22 */
  assign n3827 = r[114]; // extract
  /*# engine.vhdl:79:22 */
  assign n3829 = r[113]; // extract
  /*# engine.vhdl:79:22 */
  assign n3831 = r[112]; // extract
  /*# engine.vhdl:79:22 */
  assign n3833 = r[111]; // extract
  /*# engine.vhdl:79:22 */
  assign n3835 = r[110]; // extract
  /*# engine.vhdl:79:22 */
  assign n3837 = r[109]; // extract
  /*# engine.vhdl:79:22 */
  assign n3839 = r[108]; // extract
  /*# engine.vhdl:79:22 */
  assign n3841 = r[107]; // extract
  /*# engine.vhdl:79:22 */
  assign n3843 = r[106]; // extract
  /*# engine.vhdl:79:22 */
  assign n3845 = r[105]; // extract
  /*# engine.vhdl:79:22 */
  assign n3847 = r[104]; // extract
  /*# engine.vhdl:79:22 */
  assign n3849 = r[103]; // extract
  /*# engine.vhdl:79:22 */
  assign n3851 = r[102]; // extract
  /*# engine.vhdl:76:18 */
  assign n3852 = {n3851, n3849, n3847, n3845, n3843, n3841, n3839, n3837, n3835, n3833, n3831, n3829, n3827, n3825, n3823, n3821, n3819, n3817, n3815, n3813, n3811, n3809, n3807, n3805, n3803, n3801, n3799, n3797, n3795, n3793, n3791, n3788};
  /*# engine.vhdl:239:47 */
  assign n3853 = {26'b0, n3576};  // uext
  /*# engine.vhdl:239:47 */
  assign n3855 = 32'b00000000000000000000000000100000 - n3853;
  /*# engine.vhdl:239:44 */
  assign n3856 = n3855[30:0];  // trunc
  /*# engine.vhdl:239:27 */
  assign n3857 = n3780 << n3856;
  /*# engine.vhdl:240:40 */
  assign n3858 = {29'b0, n3456};  // uext
  /*# engine.vhdl:240:40 */
  assign n3860 = n3858 == 32'b00000000000000000000000000000010;
  /*# engine.vhdl:240:32 */
  assign n3861 = n3860 ? n3857 : n3932;
  /*# engine.vhdl:79:22 */
  assign n3868 = n3857[31]; // extract
  /*# engine.vhdl:79:22 */
  assign n3871 = n3857[30]; // extract
  /*# engine.vhdl:79:22 */
  assign n3873 = n3857[29]; // extract
  /*# engine.vhdl:79:22 */
  assign n3875 = n3857[28]; // extract
  /*# engine.vhdl:79:22 */
  assign n3877 = n3857[27]; // extract
  /*# engine.vhdl:79:22 */
  assign n3879 = n3857[26]; // extract
  /*# engine.vhdl:79:22 */
  assign n3881 = n3857[25]; // extract
  /*# engine.vhdl:79:22 */
  assign n3883 = n3857[24]; // extract
  /*# engine.vhdl:79:22 */
  assign n3885 = n3857[23]; // extract
  /*# engine.vhdl:79:22 */
  assign n3887 = n3857[22]; // extract
  /*# engine.vhdl:79:22 */
  assign n3889 = n3857[21]; // extract
  /*# engine.vhdl:79:22 */
  assign n3891 = n3857[20]; // extract
  /*# engine.vhdl:79:22 */
  assign n3893 = n3857[19]; // extract
  /*# engine.vhdl:79:22 */
  assign n3895 = n3857[18]; // extract
  /*# engine.vhdl:79:22 */
  assign n3897 = n3857[17]; // extract
  /*# engine.vhdl:79:22 */
  assign n3899 = n3857[16]; // extract
  /*# engine.vhdl:79:22 */
  assign n3901 = n3857[15]; // extract
  /*# engine.vhdl:79:22 */
  assign n3903 = n3857[14]; // extract
  /*# engine.vhdl:79:22 */
  assign n3905 = n3857[13]; // extract
  /*# engine.vhdl:79:22 */
  assign n3907 = n3857[12]; // extract
  /*# engine.vhdl:79:22 */
  assign n3909 = n3857[11]; // extract
  /*# engine.vhdl:79:22 */
  assign n3911 = n3857[10]; // extract
  /*# engine.vhdl:79:22 */
  assign n3913 = n3857[9]; // extract
  /*# engine.vhdl:79:22 */
  assign n3915 = n3857[8]; // extract
  /*# engine.vhdl:79:22 */
  assign n3917 = n3857[7]; // extract
  /*# engine.vhdl:79:22 */
  assign n3919 = n3857[6]; // extract
  /*# engine.vhdl:79:22 */
  assign n3921 = n3857[5]; // extract
  /*# engine.vhdl:79:22 */
  assign n3923 = n3857[4]; // extract
  /*# engine.vhdl:79:22 */
  assign n3925 = n3857[3]; // extract
  /*# engine.vhdl:79:22 */
  assign n3927 = n3857[2]; // extract
  /*# engine.vhdl:79:22 */
  assign n3929 = n3857[1]; // extract
  /*# engine.vhdl:79:22 */
  assign n3931 = n3857[0]; // extract
  /*# engine.vhdl:76:18 */
  assign n3932 = {n3931, n3929, n3927, n3925, n3923, n3921, n3919, n3917, n3915, n3913, n3911, n3909, n3907, n3905, n3903, n3901, n3899, n3897, n3895, n3893, n3891, n3889, n3887, n3885, n3883, n3881, n3879, n3877, n3875, n3873, n3871, n3868};
  /*# engine.vhdl:244:28 */
  assign n3933 = r[5:0]; // extract
  /*# engine.vhdl:248:35 */
  assign n3934 = instr[5:0]; // extract
  /*# engine.vhdl:249:44 */
  assign n3935 = instr[8:6]; // extract
  /*# engine.vhdl:249:30 */
  assign n3936 = {28'b0, n3935};  // uext
  /*# engine.vhdl:250:29 */
  assign n3938 = n3936 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:251:49 */
  assign n3939 = r[37:6]; // extract
  /*# engine.vhdl:251:51 */
  assign n3941 = n3939 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:251:29 */
  assign n3943 = n3936 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:252:49 */
  assign n3944 = r[37:6]; // extract
  /*# engine.vhdl:252:51 */
  assign n3946 = n3944 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:252:66 */
  assign n3947 = r[37:6]; // extract
  /*# engine.vhdl:252:68 */
  assign n3949 = n3947 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:252:29 */
  assign n3951 = n3936 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:253:49 */
  assign n3952 = r[69:38]; // extract
  /*# engine.vhdl:253:51 */
  assign n3954 = n3952 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:253:29 */
  assign n3956 = n3936 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:254:49 */
  assign n3957 = r[69:38]; // extract
  /*# engine.vhdl:254:51 */
  assign n3959 = n3957 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:254:66 */
  assign n3960 = r[69:38]; // extract
  /*# engine.vhdl:254:68 */
  assign n3962 = n3960 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:254:29 */
  assign n3964 = n3936 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:255:49 */
  assign n3965 = r[37:6]; // extract
  /*# engine.vhdl:255:56 */
  assign n3966 = r[69:38]; // extract
  /*# engine.vhdl:255:51 */
  assign n3967 = n3965 != n3966;
  /*# engine.vhdl:255:29 */
  assign n3969 = n3936 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:256:66 */
  assign n3970 = n3327[24:20]; // extract
  /*# engine.vhdl:256:29 */
  assign n3975 = n3936 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:257:54 */
  assign n3976 = r[218]; // extract
  /*# engine.vhdl:249:25 */
  assign n3978 = {n3975, n3969, n3964, n3956, n3951, n3943, n3938};
  /*# engine.vhdl:107:18 */
  assign n3979 = r[37:6]; // extract
  /*# engine.vhdl:249:25 */
  always @*
    case (n3978)
      7'b1000000: n3980 = n3979;
      7'b0100000: n3980 = n3979;
      7'b0010000: n3980 = n3979;
      7'b0001000: n3980 = n3979;
      7'b0000100: n3980 = n3949;
      7'b0000010: n3980 = n3979;
      7'b0000001: n3980 = n3979;
      default: n3980 = n3979;
    endcase
  /*# engine.vhdl:107:18 */
  assign n3981 = r[69:38]; // extract
  /*# engine.vhdl:249:25 */
  always @*
    case (n3978)
      7'b1000000: n3982 = n3981;
      7'b0100000: n3982 = n3981;
      7'b0010000: n3982 = n3962;
      7'b0001000: n3982 = n3981;
      7'b0000100: n3982 = n3981;
      7'b0000010: n3982 = n3981;
      7'b0000001: n3982 = n3981;
      default: n3982 = n3981;
    endcase
  /*# engine.vhdl:107:18 */
  assign n3983 = r[218]; // extract
  /*# engine.vhdl:249:25 */
  always @*
    case (n3978)
      7'b1000000: n3984 = n3983;
      7'b0100000: n3984 = n3983;
      7'b0010000: n3984 = n3983;
      7'b0001000: n3984 = n3983;
      7'b0000100: n3984 = n3983;
      7'b0000010: n3984 = n3983;
      7'b0000001: n3984 = n3983;
      default: n3984 = 1'b0;
    endcase
  /*# engine.vhdl:249:25 */
  always @*
    case (n3978)
      7'b1000000: n3986 = n5089;
      7'b0100000: n3986 = n3967;
      7'b0010000: n3986 = n3959;
      7'b0001000: n3986 = n3954;
      7'b0000100: n3986 = n3946;
      7'b0000010: n3986 = n3941;
      7'b0000001: n3986 = 1'b1;
      default: n3986 = n3976;
    endcase
  /*# engine.vhdl:247:21 */
  assign n3988 = n3456 == 3'b000;
  /*# engine.vhdl:261:46 */
  assign n3989 = instr[2:0]; // extract
  /*# engine.vhdl:262:44 */
  assign n3991 = instr[7:6]; // extract
  /*# engine.vhdl:262:30 */
  assign n3992 = {29'b0, n3991};  // uext
  /*# engine.vhdl:263:63 */
  assign n3993 = instr[4:0]; // extract
  /*# engine.vhdl:263:83 */
  assign n3997 = instr[8]; // extract
  /*# engine.vhdl:263:78 */
  assign n3998 = n5090 == n3997;
  /*# engine.vhdl:263:29 */
  assign n4000 = n3992 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:264:63 */
  assign n4001 = instr[4:0]; // extract
  /*# engine.vhdl:264:83 */
  assign n4005 = instr[8]; // extract
  /*# engine.vhdl:264:78 */
  assign n4006 = n5091 == n4005;
  /*# engine.vhdl:264:29 */
  assign n4008 = n3992 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:266:56 */
  assign n4011 = instr[8]; // extract
  /*# engine.vhdl:266:51 */
  assign n4012 = n5092 == n4011;
  /*# engine.vhdl:267:46 */
  assign n4013 = instr[8]; // extract
  /*# engine.vhdl:267:39 */
  assign n4014 = n4013 & n4012;
  /*# engine.vhdl:267:33 */
  assign n4020 = n4014 ? n5127 : 8'b00000000;
  /*# engine.vhdl:265:29 */
  assign n4022 = n3992 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:271:52 */
  assign n4023 = instr[5:0]; // extract
  /*# engine.vhdl:271:38 */
  assign n4024 = {25'b0, n4023};  // uext
  /*# engine.vhdl:272:37 */
  assign n4026 = n4024 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:274:64 */
  assign n4027 = r[177:146]; // extract
  /*# engine.vhdl:274:60 */
  assign n4028 = tb24 - n4027;
  /*# engine.vhdl:275:52 */
  assign n4030 = $signed(n4028) >= $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:273:37 */
  assign n4032 = n4024 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:276:37 */
  assign n4034 = n4024 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:277:55 */
  assign n4035 = r[427:425]; // extract
  /*# engine.vhdl:277:60 */
  assign n4036 = {28'b0, n4035};  // uext
  /*# engine.vhdl:277:60 */
  assign n4038 = n4036 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:277:37 */
  assign n4040 = n4024 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:278:55 */
  assign n4041 = r[430:428]; // extract
  /*# engine.vhdl:278:60 */
  assign n4042 = {28'b0, n4041};  // uext
  /*# engine.vhdl:278:60 */
  assign n4044 = $unsigned(n4042) < $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:278:37 */
  assign n4046 = n4024 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:271:33 */
  assign n4047 = {n4046, n4040, n4034, n4032, n4026};
  /*# engine.vhdl:271:33 */
  always @*
    case (n4047)
      5'b10000: n4049 = n4044;
      5'b01000: n4049 = n4038;
      5'b00100: n4049 = n3427;
      5'b00010: n4049 = n4030;
      5'b00001: n4049 = n3453;
      default: n4049 = 1'b1;
    endcase
  /*# engine.vhdl:262:25 */
  assign n4051 = {n4022, n4008, n4000};
  /*# engine.vhdl:262:25 */
  always @*
    case (n4051)
      3'b100: n4052 = n4012;
      3'b010: n4052 = n4006;
      3'b001: n4052 = n3998;
      default: n4052 = n4049;
    endcase
  /*# engine.vhdl:262:25 */
  always @*
    case (n4051)
      3'b100: n4054 = n4020;
      3'b010: n4054 = 8'b00000000;
      3'b001: n4054 = 8'b00000000;
      default: n4054 = 8'b00000000;
    endcase
  /*# engine.vhdl:282:34 */
  assign n4056 = ~n4052;
  /*# engine.vhdl:260:21 */
  assign n4058 = n3456 == 3'b001;
  /*# engine.vhdl:285:31 */
  assign n4059 = instr[8:6]; // extract
  /*# engine.vhdl:285:44 */
  assign n4060 = {28'b0, n4059};  // uext
  /*# engine.vhdl:285:44 */
  assign n4062 = n4060 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:285:25 */
  assign n4064 = n4062 ? 1'b0 : n3427;
  /*# engine.vhdl:289:43 */
  assign n4065 = n3775 | n3861;
  /*# engine.vhdl:291:54 */
  assign n4066 = n3617 & n3584;
  /*# engine.vhdl:291:43 */
  assign n4067 = n3775 | n4066;
  /*# engine.vhdl:288:25 */
  assign n4068 = n3622 ? n4065 : n4067;
  /*# engine.vhdl:294:37 */
  assign n4069 = r[139:134]; // extract
  /*# engine.vhdl:294:28 */
  assign n4070 = {1'b0, n4069};  // uext
  /*# engine.vhdl:294:49 */
  assign n4072 = {1'b0, n3576};  // uext
  /*# engine.vhdl:294:49 */
  assign n4073 = n4070 + n4072;
  /*# engine.vhdl:294:55 */
  assign n4074 = {24'b0, n4073};  // uext
  /*# engine.vhdl:294:55 */
  assign n4076 = $unsigned(n4074) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:297:44 */
  assign n4078 = r[139:134]; // extract
  /*# engine.vhdl:297:52 */
  assign n4080 = n4078 + n3576;
  /*# engine.vhdl:294:25 */
  assign n4081 = n4076 ? 6'b100000 : n4080;
  /*# engine.vhdl:284:21 */
  assign n4083 = n3456 == 3'b010;
  /*# engine.vhdl:301:37 */
  assign n4084 = r[133:102]; // extract
  /*# engine.vhdl:301:41 */
  assign n4085 = n4084 & n3584;
  /*# engine.vhdl:301:50 */
  assign n4086 = n3622 ? n4085 : n4087;
  /*# engine.vhdl:301:78 */
  assign n4087 = n3861 & n3584;
  /*# engine.vhdl:304:37 */
  assign n4088 = r[145:140]; // extract
  /*# engine.vhdl:304:28 */
  assign n4089 = {1'b0, n4088};  // uext
  /*# engine.vhdl:304:49 */
  assign n4091 = {1'b0, n3576};  // uext
  /*# engine.vhdl:304:49 */
  assign n4092 = n4089 + n4091;
  /*# engine.vhdl:304:55 */
  assign n4093 = {24'b0, n4092};  // uext
  /*# engine.vhdl:304:55 */
  assign n4095 = $unsigned(n4093) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:307:44 */
  assign n4097 = r[145:140]; // extract
  /*# engine.vhdl:307:52 */
  assign n4099 = n4097 + n3576;
  /*# engine.vhdl:304:25 */
  assign n4100 = n4095 ? 6'b100000 : n4099;
  /*# engine.vhdl:309:44 */
  assign n4101 = instr[8:6]; // extract
  /*# engine.vhdl:309:30 */
  assign n4102 = {28'b0, n4101};  // uext
  /*# engine.vhdl:310:54 */
  assign n4104 = n3327[9:5]; // extract
  /*# engine.vhdl:310:29 */
  assign n4109 = n4102 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:311:29 */
  assign n4111 = n4102 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:312:29 */
  assign n4113 = n4102 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:313:54 */
  assign n4115 = n3327[9:5]; // extract
  /*# engine.vhdl:313:29 */
  assign n4120 = n4102 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:314:51 */
  assign n4121 = n4086[5:0]; // extract
  /*# engine.vhdl:314:29 */
  assign n4123 = n4102 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:315:29 */
  assign n4125 = n4102 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:316:29 */
  assign n4128 = n4102 == 31'b0000000000000000000000000000111;
  /*# engine.vhdl:309:25 */
  assign n4129 = {n4128, n4125, n4123, n4120, n4113, n4111, n4109};
  /*# engine.vhdl:107:18 */
  assign n4130 = r[37:6]; // extract
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4131 = n4130;
      7'b0100000: n4131 = n4130;
      7'b0010000: n4131 = n4130;
      7'b0001000: n4131 = n4130;
      7'b0000100: n4131 = n4130;
      7'b0000010: n4131 = n4086;
      7'b0000001: n4131 = n4130;
      default: n4131 = n4130;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4132 = r[69:38]; // extract
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4133 = n4132;
      7'b0100000: n4133 = n4132;
      7'b0010000: n4133 = n4132;
      7'b0001000: n4133 = n4132;
      7'b0000100: n4133 = n4086;
      7'b0000010: n4133 = n4132;
      7'b0000001: n4133 = n4132;
      default: n4133 = n4132;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4134 = r[101:70]; // extract
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4135 = n4086;
      7'b0100000: n4135 = n4134;
      7'b0010000: n4135 = n4134;
      7'b0001000: n4135 = n4134;
      7'b0000100: n4135 = n4134;
      7'b0000010: n4135 = n4134;
      7'b0000001: n4135 = n4134;
      default: n4135 = n4134;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4136 = r[139:134]; // extract
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4137 = n3576;
      7'b0100000: n4137 = n4136;
      7'b0010000: n4137 = n4136;
      7'b0001000: n4137 = n4136;
      7'b0000100: n4137 = n4136;
      7'b0000010: n4137 = n4136;
      7'b0000001: n4137 = n4136;
      default: n4137 = n4136;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4138 = r[177:146]; // extract
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4139 = n4138;
      7'b0100000: n4139 = n4086;
      7'b0010000: n4139 = n4138;
      7'b0001000: n4139 = n4138;
      7'b0000100: n4139 = n4138;
      7'b0000010: n4139 = n4138;
      7'b0000001: n4139 = n4138;
      default: n4139 = n4138;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4140 = n3933;
      7'b0100000: n4140 = n3933;
      7'b0010000: n4140 = n4121;
      7'b0001000: n4140 = n3933;
      7'b0000100: n4140 = n3933;
      7'b0000010: n4140 = n3933;
      7'b0000001: n4140 = n3933;
      default: n4140 = n3933;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4143 = 1'b0;
      7'b0100000: n4143 = 1'b0;
      7'b0010000: n4143 = 1'b1;
      7'b0001000: n4143 = 1'b0;
      7'b0000100: n4143 = 1'b0;
      7'b0000010: n4143 = 1'b0;
      7'b0000001: n4143 = 1'b0;
      default: n4143 = 1'b0;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4147 = 1'b0;
      7'b0100000: n4147 = 1'b0;
      7'b0010000: n4147 = 1'b0;
      7'b0001000: n4147 = 1'b1;
      7'b0000100: n4147 = 1'b0;
      7'b0000010: n4147 = 1'b0;
      7'b0000001: n4147 = 1'b1;
      default: n4147 = 1'b0;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4151 = 1'b0;
      7'b0100000: n4151 = 1'b0;
      7'b0010000: n4151 = 1'b0;
      7'b0001000: n4151 = 1'b1;
      7'b0000100: n4151 = 1'b0;
      7'b0000010: n4151 = 1'b0;
      7'b0000001: n4151 = 1'b0;
      default: n4151 = 1'b0;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4153 = 5'b00000;
      7'b0100000: n4153 = 5'b00000;
      7'b0010000: n4153 = 5'b00000;
      7'b0001000: n4153 = n4115;
      7'b0000100: n4153 = 5'b00000;
      7'b0000010: n4153 = 5'b00000;
      7'b0000001: n4153 = n4104;
      default: n4153 = 5'b00000;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4155 = 6'b000000;
      7'b0100000: n4155 = 6'b000000;
      7'b0010000: n4155 = 6'b000000;
      7'b0001000: n4155 = n3576;
      7'b0000100: n4155 = 6'b000000;
      7'b0000010: n4155 = 6'b000000;
      7'b0000001: n4155 = n3576;
      default: n4155 = 6'b000000;
    endcase
  /*# engine.vhdl:309:25 */
  always @*
    case (n4129)
      7'b1000000: n4157 = 32'b00000000000000000000000000000000;
      7'b0100000: n4157 = 32'b00000000000000000000000000000000;
      7'b0010000: n4157 = 32'b00000000000000000000000000000000;
      7'b0001000: n4157 = n4086;
      7'b0000100: n4157 = 32'b00000000000000000000000000000000;
      7'b0000010: n4157 = 32'b00000000000000000000000000000000;
      7'b0000001: n4157 = n4086;
      default: n4157 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:300:21 */
  assign n4159 = n3456 == 3'b011;
  /*# engine.vhdl:321:44 */
  assign n4160 = instr[8:7]; // extract
  /*# engine.vhdl:321:30 */
  assign n4161 = {29'b0, n4160};  // uext
  /*# engine.vhdl:323:44 */
  assign n4162 = instr[6]; // extract
  /*# engine.vhdl:323:60 */
  assign n4163 = r[139:134]; // extract
  /*# engine.vhdl:323:74 */
  assign n4164 = n3327[57:52]; // extract
  /*# engine.vhdl:323:68 */
  assign n4165 = $unsigned(n4163) < $unsigned(n4164);
  /*# engine.vhdl:323:54 */
  assign n4166 = n4165 & n4162;
  /*# engine.vhdl:323:36 */
  assign n4167 = ~n4166;
  /*# engine.vhdl:324:42 */
  assign n4168 = r[430:428]; // extract
  /*# engine.vhdl:324:47 */
  assign n4169 = {28'b0, n4168};  // uext
  /*# engine.vhdl:324:47 */
  assign n4171 = $unsigned(n4169) >= $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:325:47 */
  assign n4172 = instr[5]; // extract
  /*# engine.vhdl:107:18 */
  assign n4176 = r[101:70]; // extract
  /*# engine.vhdl:325:41 */
  assign n4177 = n4172 ? n4176 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:107:18 */
  assign n4178 = r[139:134]; // extract
  /*# engine.vhdl:325:41 */
  assign n4179 = n4172 ? n4178 : 6'b000000;
  /*# engine.vhdl:107:18 */
  assign n4180 = r[218]; // extract
  /*# engine.vhdl:325:41 */
  assign n4181 = n4172 ? n4180 : 1'b1;
  /*# engine.vhdl:325:41 */
  assign n4184 = n4172 ? 1'b1 : 1'b0;
  /*# engine.vhdl:334:53 */
  assign n4185 = r[101:70]; // extract
  /*# engine.vhdl:324:37 */
  assign n4188 = n4171 ? n4177 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:324:37 */
  assign n4189 = n4171 ? n4179 : 6'b000000;
  /*# engine.vhdl:107:18 */
  assign n4190 = r[218]; // extract
  /*# engine.vhdl:323:33 */
  assign n4191 = n4204 ? n4181 : n4190;
  /*# engine.vhdl:324:37 */
  assign n4193 = n4171 ? n4184 : 1'b0;
  /*# engine.vhdl:324:37 */
  assign n4196 = n4171 ? 1'b0 : 1'b1;
  /*# engine.vhdl:324:37 */
  assign n4198 = n4171 ? 32'b00000000000000000000000000000000 : n4185;
  /*# engine.vhdl:107:18 */
  assign n4199 = r[101:70]; // extract
  /*# engine.vhdl:323:33 */
  assign n4200 = n4167 ? n4188 : n4199;
  /*# engine.vhdl:107:18 */
  assign n4201 = r[139:134]; // extract
  /*# engine.vhdl:323:33 */
  assign n4202 = n4167 ? n4189 : n4201;
  /*# engine.vhdl:323:33 */
  assign n4204 = n4171 & n4167;
  /*# engine.vhdl:323:33 */
  assign n4206 = n4167 ? n4193 : 1'b0;
  /*# engine.vhdl:323:33 */
  assign n4208 = n4167 ? n4196 : 1'b0;
  /*# engine.vhdl:323:33 */
  assign n4210 = n4167 ? n4198 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:322:29 */
  assign n4212 = n4161 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:340:44 */
  assign n4213 = instr[6]; // extract
  /*# engine.vhdl:340:60 */
  assign n4214 = r[145:140]; // extract
  /*# engine.vhdl:340:74 */
  assign n4215 = n3327[63:58]; // extract
  /*# engine.vhdl:340:68 */
  assign n4216 = $unsigned(n4214) < $unsigned(n4215);
  /*# engine.vhdl:340:54 */
  assign n4217 = n4216 & n4213;
  /*# engine.vhdl:340:36 */
  assign n4218 = ~n4217;
  /*# engine.vhdl:341:42 */
  assign n4219 = r[427:425]; // extract
  /*# engine.vhdl:341:47 */
  assign n4220 = {28'b0, n4219};  // uext
  /*# engine.vhdl:341:47 */
  assign n4222 = n4220 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:342:47 */
  assign n4223 = instr[5]; // extract
  /*# engine.vhdl:345:56 */
  assign n4224 = r[37:6]; // extract
  /*# engine.vhdl:107:18 */
  assign n4226 = r[133:102]; // extract
  /*# engine.vhdl:342:41 */
  assign n4227 = n4223 ? n4226 : n4224;
  /*# engine.vhdl:107:18 */
  assign n4228 = r[145:140]; // extract
  /*# engine.vhdl:342:41 */
  assign n4229 = n4223 ? n4228 : 6'b000000;
  /*# engine.vhdl:342:41 */
  assign n4232 = n4223 ? 1'b1 : 1'b0;
  /*# engine.vhdl:350:54 */
  assign n4233 = r[360:329]; // extract
  /*# engine.vhdl:341:37 */
  assign n4235 = n4222 ? n4227 : n4233;
  /*# engine.vhdl:341:37 */
  assign n4236 = n4222 ? n4229 : 6'b000000;
  /*# engine.vhdl:341:37 */
  assign n4238 = n4222 ? n4232 : 1'b0;
  /*# engine.vhdl:341:37 */
  assign n4241 = n4222 ? 1'b0 : 1'b1;
  /*# engine.vhdl:107:18 */
  assign n4242 = r[133:102]; // extract
  /*# engine.vhdl:340:33 */
  assign n4243 = n4218 ? n4235 : n4242;
  /*# engine.vhdl:107:18 */
  assign n4244 = r[145:140]; // extract
  /*# engine.vhdl:340:33 */
  assign n4245 = n4218 ? n4236 : n4244;
  /*# engine.vhdl:340:33 */
  assign n4247 = n4218 ? n4238 : 1'b0;
  /*# engine.vhdl:340:33 */
  assign n4249 = n4218 ? n4241 : 1'b0;
  /*# engine.vhdl:339:29 */
  assign n4251 = n4161 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:355:54 */
  assign n4252 = instr[2:0]; // extract
  /*# engine.vhdl:356:39 */
  assign n4254 = instr[6]; // extract
  /*# engine.vhdl:358:41 */
  assign n4259 = r[223]; // extract
  /*# engine.vhdl:358:50 */
  assign n4260 = ~n4259;
  /*# engine.vhdl:360:43 */
  assign n4265 = instr[5]; // extract
  /*# engine.vhdl:107:18 */
  assign n4267 = r[223]; // extract
  /*# engine.vhdl:360:37 */
  assign n4268 = n4265 ? 1'b1 : n4267;
  /*# engine.vhdl:360:37 */
  assign n4271 = n4265 ? 1'b1 : 1'b0;
  /*# engine.vhdl:366:40 */
  assign n4274 = ~n5198;
  /*# engine.vhdl:107:18 */
  assign n4276 = r[223]; // extract
  /*# engine.vhdl:366:37 */
  assign n4277 = n4274 ? 1'b0 : n4276;
  /*# engine.vhdl:358:33 */
  assign n4278 = n4260 ? n4268 : n4277;
  /*# engine.vhdl:358:33 */
  assign n4279 = n4260 ? n4271 : n5198;
  /*# engine.vhdl:358:33 */
  assign n4281 = n4260 ? n5197 : 8'b00000000;
  /*# engine.vhdl:107:18 */
  assign n4282 = r[223]; // extract
  /*# engine.vhdl:356:33 */
  assign n4283 = n4254 ? n4282 : n4278;
  /*# engine.vhdl:356:33 */
  assign n4285 = n4254 ? 1'b0 : n4279;
  /*# engine.vhdl:356:33 */
  assign n4287 = n4254 ? 8'b00000000 : n4281;
  /*# engine.vhdl:356:33 */
  assign n4289 = n4254 ? n5162 : 8'b00000000;
  /*# engine.vhdl:354:29 */
  assign n4291 = n4161 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:321:25 */
  assign n4292 = {n4291, n4251, n4212};
  /*# engine.vhdl:107:18 */
  assign n4293 = r[101:70]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4294 = n4293;
      3'b010: n4294 = n4293;
      3'b001: n4294 = n4200;
      default: n4294 = n4293;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4295 = r[133:102]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4296 = n4295;
      3'b010: n4296 = n4243;
      3'b001: n4296 = n4295;
      default: n4296 = n4295;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4297 = r[139:134]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4298 = n4297;
      3'b010: n4298 = n4297;
      3'b001: n4298 = n4202;
      default: n4298 = n4297;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4299 = r[145:140]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4300 = n4299;
      3'b010: n4300 = n4245;
      3'b001: n4300 = n4299;
      default: n4300 = n4299;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4301 = r[218]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4302 = n4301;
      3'b010: n4302 = n4301;
      3'b001: n4302 = n4191;
      default: n4302 = n4301;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4303 = r[223]; // extract
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4304 = n4283;
      3'b010: n4304 = n4303;
      3'b001: n4304 = n4303;
      default: n4304 = n4303;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4306 = n4285;
      3'b010: n4306 = n4247;
      3'b001: n4306 = n4206;
      default: n4306 = 1'b0;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4308 = n4287;
      3'b010: n4308 = 8'b00000000;
      3'b001: n4308 = 8'b00000000;
      default: n4308 = 8'b00000000;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4310 = n4289;
      3'b010: n4310 = 8'b00000000;
      3'b001: n4310 = 8'b00000000;
      default: n4310 = 8'b00000000;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4312 = 1'b0;
      3'b010: n4312 = n4249;
      3'b001: n4312 = 1'b0;
      default: n4312 = 1'b0;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4314 = 1'b0;
      3'b010: n4314 = 1'b0;
      3'b001: n4314 = n4208;
      default: n4314 = 1'b0;
    endcase
  /*# engine.vhdl:321:25 */
  always @*
    case (n4292)
      3'b100: n4316 = 32'b00000000000000000000000000000000;
      3'b010: n4316 = 32'b00000000000000000000000000000000;
      3'b001: n4316 = n4210;
      default: n4316 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:320:21 */
  assign n4319 = n3456 == 3'b100;
  /*# engine.vhdl:374:47 */
  assign n4320 = instr[8:6]; // extract
  /*# engine.vhdl:375:47 */
  assign n4322 = instr[5:4]; // extract
  /*# engine.vhdl:376:47 */
  assign n4324 = instr[2:0]; // extract
  /*# engine.vhdl:377:42 */
  assign n4327 = {28'b0, n4324};  // uext
  /*# engine.vhdl:377:55 */
  assign n4328 = r[37:6]; // extract
  /*# engine.vhdl:377:60 */
  assign n4329 = r[69:38]; // extract
  /*# engine.vhdl:377:71 */
  assign n4330 = r[101:70]; // extract
  /*# engine.vhdl:377:78 */
  assign n4331 = r[133:102]; // extract
  /*# engine.vhdl:157:17 */
  assign n4337 = n4327 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:158:17 */
  assign n4339 = n4327 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:159:17 */
  assign n4341 = n4327 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:160:17 */
  assign n4344 = n4327 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:161:17 */
  assign n4346 = n4327 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:162:17 */
  assign n4348 = n4327 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:163:17 */
  assign n4350 = n4327 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:156:13 */
  assign n4351 = {n4350, n4348, n4346, n4344, n4341, n4339, n4337};
  /*# engine.vhdl:156:13 */
  always @*
    case (n4351)
      7'b1000000: n4352 = n4330;
      7'b0100000: n4352 = tb24;
      7'b0010000: n4352 = n3428;
      7'b0001000: n4352 = 32'b00000000000000000000000000000000;
      7'b0000100: n4352 = n4329;
      7'b0000010: n4352 = n4328;
      7'b0000001: n4352 = n5088;
      default: n4352 = n4331;
    endcase
  /*# engine.vhdl:378:33 */
  assign n4353 = {29'b0, n4324};  // uext
  /*# engine.vhdl:378:33 */
  assign n4355 = n4353 == 32'b00000000000000000000000000000100;
  /*# engine.vhdl:378:25 */
  assign n4357 = n4355 ? 1'b0 : n3427;
  /*# engine.vhdl:382:29 */
  assign n4359 = n4320 == 3'b000;
  /*# engine.vhdl:383:48 */
  assign n4360 = r[37:6]; // extract
  /*# engine.vhdl:383:29 */
  assign n4362 = n4320 == 3'b001;
  /*# engine.vhdl:384:48 */
  assign n4363 = r[69:38]; // extract
  /*# engine.vhdl:384:29 */
  assign n4365 = n4320 == 3'b010;
  /*# engine.vhdl:385:48 */
  assign n4366 = r[177:146]; // extract
  /*# engine.vhdl:385:29 */
  assign n4368 = n4320 == 3'b011;
  /*# engine.vhdl:386:55 */
  assign n4369 = r[5:0]; // extract
  /*# engine.vhdl:386:46 */
  assign n4370 = {26'b0, n4369};  // uext
  /*# engine.vhdl:386:29 */
  assign n4372 = n4320 == 3'b100;
  /*# engine.vhdl:387:48 */
  assign n4373 = r[101:70]; // extract
  /*# engine.vhdl:387:29 */
  assign n4375 = n4320 == 3'b101;
  /*# engine.vhdl:388:48 */
  assign n4376 = r[133:102]; // extract
  /*# engine.vhdl:388:29 */
  assign n4378 = n4320 == 3'b110;
  /*# engine.vhdl:389:60 */
  assign n4379 = r[197:178]; // extract
  /*# engine.vhdl:389:51 */
  assign n4380 = {12'b0, n4379};  // uext
  /*# engine.vhdl:381:25 */
  assign n4381 = {n4378, n4375, n4372, n4368, n4365, n4362, n4359};
  /*# engine.vhdl:381:25 */
  always @*
    case (n4381)
      7'b1000000: n4383 = n4376;
      7'b0100000: n4383 = n4373;
      7'b0010000: n4383 = n4370;
      7'b0001000: n4383 = n4366;
      7'b0000100: n4383 = n4363;
      7'b0000010: n4383 = n4360;
      7'b0000001: n4383 = 32'b00000000000000000000000000000000;
      default: n4383 = n4380;
    endcase
  /*# engine.vhdl:392:29 */
  assign n4385 = n4322 == 2'b00;
  /*# engine.vhdl:393:46 */
  assign n4386 = ~n4352;
  /*# engine.vhdl:393:29 */
  assign n4388 = n4322 == 2'b01;
  /*# engine.vhdl:394:50 */
  assign n4389 = n4383 + n4352;
  /*# engine.vhdl:394:29 */
  assign n4391 = n4322 == 2'b10;
  /*# engine.vhdl:396:44 */
  assign n4392 = n4383 - n4352;
  /*# engine.vhdl:397:53 */
  assign n4393 = $unsigned(n4383) < $unsigned(n4352);
  /*# engine.vhdl:397:44 */
  assign n4395 = n4393 ? 1'b1 : 1'b0;
  /*# engine.vhdl:391:25 */
  assign n4397 = {n4391, n4388, n4385};
  /*# engine.vhdl:107:18 */
  assign n4398 = r[218]; // extract
  /*# engine.vhdl:391:25 */
  always @*
    case (n4397)
      3'b100: n4399 = n4398;
      3'b010: n4399 = n4398;
      3'b001: n4399 = n4398;
      default: n4399 = n4395;
    endcase
  /*# engine.vhdl:391:25 */
  always @*
    case (n4397)
      3'b100: n4400 = n4389;
      3'b010: n4400 = n4386;
      3'b001: n4400 = n4352;
      default: n4400 = n4392;
    endcase
  /*# engine.vhdl:400:54 */
  assign n4402 = n3327[9:5]; // extract
  /*# engine.vhdl:400:79 */
  assign n4403 = n3327[30:25]; // extract
  /*# engine.vhdl:400:29 */
  assign n4408 = n4320 == 3'b000;
  /*# engine.vhdl:401:29 */
  assign n4410 = n4320 == 3'b001;
  /*# engine.vhdl:402:29 */
  assign n4412 = n4320 == 3'b010;
  /*# engine.vhdl:403:29 */
  assign n4414 = n4320 == 3'b011;
  /*# engine.vhdl:404:49 */
  assign n4415 = n4400[5:0]; // extract
  /*# engine.vhdl:404:29 */
  assign n4417 = n4320 == 3'b100;
  /*# engine.vhdl:405:29 */
  assign n4420 = n4320 == 3'b101;
  /*# engine.vhdl:406:29 */
  assign n4423 = n4320 == 3'b110;
  /*# engine.vhdl:407:57 */
  assign n4424 = n4400[19:0]; // extract
  /*# engine.vhdl:399:25 */
  assign n4426 = {n4423, n4420, n4417, n4414, n4412, n4410, n4408};
  /*# engine.vhdl:107:18 */
  assign n4427 = r[37:6]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4428 = n4427;
      7'b0100000: n4428 = n4427;
      7'b0010000: n4428 = n4427;
      7'b0001000: n4428 = n4427;
      7'b0000100: n4428 = n4427;
      7'b0000010: n4428 = n4400;
      7'b0000001: n4428 = n4427;
      default: n4428 = n4427;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4429 = r[69:38]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4430 = n4429;
      7'b0100000: n4430 = n4429;
      7'b0010000: n4430 = n4429;
      7'b0001000: n4430 = n4429;
      7'b0000100: n4430 = n4400;
      7'b0000010: n4430 = n4429;
      7'b0000001: n4430 = n4429;
      default: n4430 = n4429;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4431 = r[101:70]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4432 = n4431;
      7'b0100000: n4432 = n4400;
      7'b0010000: n4432 = n4431;
      7'b0001000: n4432 = n4431;
      7'b0000100: n4432 = n4431;
      7'b0000010: n4432 = n4431;
      7'b0000001: n4432 = n4431;
      default: n4432 = n4431;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4433 = r[133:102]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4434 = n4400;
      7'b0100000: n4434 = n4433;
      7'b0010000: n4434 = n4433;
      7'b0001000: n4434 = n4433;
      7'b0000100: n4434 = n4433;
      7'b0000010: n4434 = n4433;
      7'b0000001: n4434 = n4433;
      default: n4434 = n4433;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4435 = r[139:134]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4436 = n4435;
      7'b0100000: n4436 = 6'b000000;
      7'b0010000: n4436 = n4435;
      7'b0001000: n4436 = n4435;
      7'b0000100: n4436 = n4435;
      7'b0000010: n4436 = n4435;
      7'b0000001: n4436 = n4435;
      default: n4436 = n4435;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4437 = r[145:140]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4438 = 6'b000000;
      7'b0100000: n4438 = n4437;
      7'b0010000: n4438 = n4437;
      7'b0001000: n4438 = n4437;
      7'b0000100: n4438 = n4437;
      7'b0000010: n4438 = n4437;
      7'b0000001: n4438 = n4437;
      default: n4438 = n4437;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4439 = r[177:146]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4440 = n4439;
      7'b0100000: n4440 = n4439;
      7'b0010000: n4440 = n4439;
      7'b0001000: n4440 = n4400;
      7'b0000100: n4440 = n4439;
      7'b0000010: n4440 = n4439;
      7'b0000001: n4440 = n4439;
      default: n4440 = n4439;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4441 = r[197:178]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4442 = n4441;
      7'b0100000: n4442 = n4441;
      7'b0010000: n4442 = n4441;
      7'b0001000: n4442 = n4441;
      7'b0000100: n4442 = n4441;
      7'b0000010: n4442 = n4441;
      7'b0000001: n4442 = n4441;
      default: n4442 = n4424;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4443 = r[217:198]; // extract
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4444 = n4443;
      7'b0100000: n4444 = n4443;
      7'b0010000: n4444 = n4443;
      7'b0001000: n4444 = n4443;
      7'b0000100: n4444 = n4443;
      7'b0000010: n4444 = n4443;
      7'b0000001: n4444 = n4443;
      default: n4444 = 20'b00000000000000000000;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4445 = n3933;
      7'b0100000: n4445 = n3933;
      7'b0010000: n4445 = n4415;
      7'b0001000: n4445 = n3933;
      7'b0000100: n4445 = n3933;
      7'b0000010: n4445 = n3933;
      7'b0000001: n4445 = n3933;
      default: n4445 = n3933;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4448 = 1'b0;
      7'b0100000: n4448 = 1'b0;
      7'b0010000: n4448 = 1'b1;
      7'b0001000: n4448 = 1'b0;
      7'b0000100: n4448 = 1'b0;
      7'b0000010: n4448 = 1'b0;
      7'b0000001: n4448 = 1'b0;
      default: n4448 = 1'b0;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4451 = 1'b0;
      7'b0100000: n4451 = 1'b0;
      7'b0010000: n4451 = 1'b0;
      7'b0001000: n4451 = 1'b0;
      7'b0000100: n4451 = 1'b0;
      7'b0000010: n4451 = 1'b0;
      7'b0000001: n4451 = 1'b1;
      default: n4451 = 1'b0;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4453 = 5'b00000;
      7'b0100000: n4453 = 5'b00000;
      7'b0010000: n4453 = 5'b00000;
      7'b0001000: n4453 = 5'b00000;
      7'b0000100: n4453 = 5'b00000;
      7'b0000010: n4453 = 5'b00000;
      7'b0000001: n4453 = n4402;
      default: n4453 = 5'b00000;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4455 = 6'b000000;
      7'b0100000: n4455 = 6'b000000;
      7'b0010000: n4455 = 6'b000000;
      7'b0001000: n4455 = 6'b000000;
      7'b0000100: n4455 = 6'b000000;
      7'b0000010: n4455 = 6'b000000;
      7'b0000001: n4455 = n4403;
      default: n4455 = 6'b000000;
    endcase
  /*# engine.vhdl:399:25 */
  always @*
    case (n4426)
      7'b1000000: n4457 = 32'b00000000000000000000000000000000;
      7'b0100000: n4457 = 32'b00000000000000000000000000000000;
      7'b0010000: n4457 = 32'b00000000000000000000000000000000;
      7'b0001000: n4457 = 32'b00000000000000000000000000000000;
      7'b0000100: n4457 = 32'b00000000000000000000000000000000;
      7'b0000010: n4457 = 32'b00000000000000000000000000000000;
      7'b0000001: n4457 = n4400;
      default: n4457 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:373:21 */
  assign n4459 = n3456 == 3'b101;
  /*# engine.vhdl:411:42 */
  assign n4460 = instr[5:0]; // extract
  /*# engine.vhdl:411:32 */
  assign n4461 = {26'b0, n4460};  // uext
  /*# engine.vhdl:412:44 */
  assign n4462 = instr[8:6]; // extract
  /*# engine.vhdl:412:30 */
  assign n4463 = {28'b0, n4462};  // uext
  /*# engine.vhdl:413:54 */
  assign n4465 = n3327[14:10]; // extract
  /*# engine.vhdl:413:79 */
  assign n4466 = n3327[33:31]; // extract
  /*# engine.vhdl:151:13 */
  assign n4470 = {3'b0, n4466};  // uext
  /*# engine.vhdl:413:29 */
  assign n4472 = n4463 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:414:29 */
  assign n4474 = n4463 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:415:29 */
  assign n4476 = n4463 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:416:54 */
  assign n4478 = n3327[14:10]; // extract
  /*# engine.vhdl:416:79 */
  assign n4479 = n3327[33:31]; // extract
  /*# engine.vhdl:151:13 */
  assign n4483 = {3'b0, n4479};  // uext
  /*# engine.vhdl:416:29 */
  assign n4485 = n4463 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:417:52 */
  assign n4486 = n4461[19:0]; // extract
  /*# engine.vhdl:417:29 */
  assign n4489 = n4463 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:418:53 */
  assign n4490 = instr[5:0]; // extract
  /*# engine.vhdl:418:29 */
  assign n4493 = n4463 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:419:69 */
  assign n4494 = instr[1:0]; // extract
  /*# engine.vhdl:419:29 */
  assign n4497 = n4463 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:420:54 */
  assign n4498 = instr[0]; // extract
  /*# engine.vhdl:412:25 */
  assign n4499 = {n4497, n4493, n4489, n4485, n4476, n4474, n4472};
  /*# engine.vhdl:107:18 */
  assign n4500 = r[37:6]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4501 = n4500;
      7'b0100000: n4501 = n4500;
      7'b0010000: n4501 = n4500;
      7'b0001000: n4501 = n4500;
      7'b0000100: n4501 = n4500;
      7'b0000010: n4501 = n4461;
      7'b0000001: n4501 = n4500;
      default: n4501 = n4500;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4502 = r[69:38]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4503 = n4502;
      7'b0100000: n4503 = n4502;
      7'b0010000: n4503 = n4502;
      7'b0001000: n4503 = n4502;
      7'b0000100: n4503 = n4461;
      7'b0000010: n4503 = n4502;
      7'b0000001: n4503 = n4502;
      default: n4503 = n4502;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4504 = r[197:178]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4505 = n4504;
      7'b0100000: n4505 = n4504;
      7'b0010000: n4505 = n4486;
      7'b0001000: n4505 = n4504;
      7'b0000100: n4505 = n4504;
      7'b0000010: n4505 = n4504;
      7'b0000001: n4505 = n4504;
      default: n4505 = n4504;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4506 = r[217:198]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4507 = n4506;
      7'b0100000: n4507 = n4506;
      7'b0010000: n4507 = 20'b00000000000000000000;
      7'b0001000: n4507 = n4506;
      7'b0000100: n4507 = n4506;
      7'b0000010: n4507 = n4506;
      7'b0000001: n4507 = n4506;
      default: n4507 = n4506;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4508 = r[218]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4509 = n4508;
      7'b0100000: n4509 = n4508;
      7'b0010000: n4509 = n4508;
      7'b0001000: n4509 = n4508;
      7'b0000100: n4509 = n4508;
      7'b0000010: n4509 = n4508;
      7'b0000001: n4509 = n4508;
      default: n4509 = n4498;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4510 = r[261:256]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4511 = n4510;
      7'b0100000: n4511 = n4490;
      7'b0010000: n4511 = n4510;
      7'b0001000: n4511 = n4510;
      7'b0000100: n4511 = n4510;
      7'b0000010: n4511 = n4510;
      7'b0000001: n4511 = n4510;
      default: n4511 = n4510;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4512 = r[263:262]; // extract
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4513 = n4494;
      7'b0100000: n4513 = n4512;
      7'b0010000: n4513 = n4512;
      7'b0001000: n4513 = n4512;
      7'b0000100: n4513 = n4512;
      7'b0000010: n4513 = n4512;
      7'b0000001: n4513 = n4512;
      default: n4513 = n4512;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4514 = 1'b0;
      7'b0100000: n4514 = 1'b0;
      7'b0010000: n4514 = n3427;
      7'b0001000: n4514 = n3427;
      7'b0000100: n4514 = n3427;
      7'b0000010: n4514 = n3427;
      7'b0000001: n4514 = n3427;
      default: n4514 = n3427;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4518 = 1'b0;
      7'b0100000: n4518 = 1'b0;
      7'b0010000: n4518 = 1'b0;
      7'b0001000: n4518 = 1'b1;
      7'b0000100: n4518 = 1'b0;
      7'b0000010: n4518 = 1'b0;
      7'b0000001: n4518 = 1'b1;
      default: n4518 = 1'b0;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4522 = 1'b0;
      7'b0100000: n4522 = 1'b0;
      7'b0010000: n4522 = 1'b0;
      7'b0001000: n4522 = 1'b1;
      7'b0000100: n4522 = 1'b0;
      7'b0000010: n4522 = 1'b0;
      7'b0000001: n4522 = 1'b0;
      default: n4522 = 1'b0;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4524 = 5'b00000;
      7'b0100000: n4524 = 5'b00000;
      7'b0010000: n4524 = 5'b00000;
      7'b0001000: n4524 = n4478;
      7'b0000100: n4524 = 5'b00000;
      7'b0000010: n4524 = 5'b00000;
      7'b0000001: n4524 = n4465;
      default: n4524 = 5'b00000;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4526 = 6'b000000;
      7'b0100000: n4526 = 6'b000000;
      7'b0010000: n4526 = 6'b000000;
      7'b0001000: n4526 = n4483;
      7'b0000100: n4526 = 6'b000000;
      7'b0000010: n4526 = 6'b000000;
      7'b0000001: n4526 = n4470;
      default: n4526 = 6'b000000;
    endcase
  /*# engine.vhdl:412:25 */
  always @*
    case (n4499)
      7'b1000000: n4528 = 32'b00000000000000000000000000000000;
      7'b0100000: n4528 = 32'b00000000000000000000000000000000;
      7'b0010000: n4528 = 32'b00000000000000000000000000000000;
      7'b0001000: n4528 = n4461;
      7'b0000100: n4528 = 32'b00000000000000000000000000000000;
      7'b0000010: n4528 = 32'b00000000000000000000000000000000;
      7'b0000001: n4528 = n4461;
      default: n4528 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:410:21 */
  assign n4530 = n3456 == 3'b110;
  /*# engine.vhdl:424:31 */
  assign n4531 = instr[8:6]; // extract
  /*# engine.vhdl:424:44 */
  assign n4532 = {28'b0, n4531};  // uext
  /*# engine.vhdl:424:44 */
  assign n4534 = n4532 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:426:48 */
  assign n4535 = instr[0]; // extract
  /*# engine.vhdl:426:38 */
  assign n4567 = {n4535, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  /*# engine.vhdl:424:25 */
  assign n4568 = n4534 ? n4567 : n3449;
  /*# engine.vhdl:246:17 */
  assign n4569 = {n4530, n4459, n4319, n4159, n4083, n4058, n3988};
  /*# engine.vhdl:107:18 */
  assign n4570 = r[37:6]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4571 = n4501;
      7'b0100000: n4571 = n4428;
      7'b0010000: n4571 = n4570;
      7'b0001000: n4571 = n4131;
      7'b0000100: n4571 = n4570;
      7'b0000010: n4571 = n4570;
      7'b0000001: n4571 = n3980;
      default: n4571 = n4570;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4572 = r[69:38]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4573 = n4503;
      7'b0100000: n4573 = n4430;
      7'b0010000: n4573 = n4572;
      7'b0001000: n4573 = n4133;
      7'b0000100: n4573 = n4572;
      7'b0000010: n4573 = n4572;
      7'b0000001: n4573 = n3982;
      default: n4573 = n4572;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4574 = r[101:70]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4575 = n4574;
      7'b0100000: n4575 = n4432;
      7'b0010000: n4575 = n4294;
      7'b0001000: n4575 = n4135;
      7'b0000100: n4575 = n4068;
      7'b0000010: n4575 = n4574;
      7'b0000001: n4575 = n4574;
      default: n4575 = n4574;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4576 = r[133:102]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4577 = n4576;
      7'b0100000: n4577 = n4434;
      7'b0010000: n4577 = n4296;
      7'b0001000: n4577 = n3775;
      7'b0000100: n4577 = n4576;
      7'b0000010: n4577 = n4576;
      7'b0000001: n4577 = n4576;
      default: n4577 = n4576;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4578 = r[139:134]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4579 = n4578;
      7'b0100000: n4579 = n4436;
      7'b0010000: n4579 = n4298;
      7'b0001000: n4579 = n4137;
      7'b0000100: n4579 = n4081;
      7'b0000010: n4579 = n4578;
      7'b0000001: n4579 = n4578;
      default: n4579 = n4578;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4580 = r[145:140]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4581 = n4580;
      7'b0100000: n4581 = n4438;
      7'b0010000: n4581 = n4300;
      7'b0001000: n4581 = n4100;
      7'b0000100: n4581 = n4580;
      7'b0000010: n4581 = n4580;
      7'b0000001: n4581 = n4580;
      default: n4581 = n4580;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4582 = r[177:146]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4583 = n4582;
      7'b0100000: n4583 = n4440;
      7'b0010000: n4583 = n4582;
      7'b0001000: n4583 = n4139;
      7'b0000100: n4583 = n4582;
      7'b0000010: n4583 = n4582;
      7'b0000001: n4583 = n4582;
      default: n4583 = n4582;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4584 = r[197:178]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4585 = n4505;
      7'b0100000: n4585 = n4442;
      7'b0010000: n4585 = n4584;
      7'b0001000: n4585 = n4584;
      7'b0000100: n4585 = n4584;
      7'b0000010: n4585 = n4584;
      7'b0000001: n4585 = n4584;
      default: n4585 = n4584;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4586 = r[217:198]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4587 = n4507;
      7'b0100000: n4587 = n4444;
      7'b0010000: n4587 = n4586;
      7'b0001000: n4587 = n4586;
      7'b0000100: n4587 = n4586;
      7'b0000010: n4587 = n4586;
      7'b0000001: n4587 = n4586;
      default: n4587 = n4586;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4588 = r[218]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4589 = n4509;
      7'b0100000: n4589 = n4399;
      7'b0010000: n4589 = n4302;
      7'b0001000: n4589 = n4588;
      7'b0000100: n4589 = n4588;
      7'b0000010: n4589 = n4588;
      7'b0000001: n4589 = n3984;
      default: n4589 = n4588;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4590 = r[223]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4591 = n4590;
      7'b0100000: n4591 = n4590;
      7'b0010000: n4591 = n4304;
      7'b0001000: n4591 = n4590;
      7'b0000100: n4591 = n4590;
      7'b0000010: n4591 = n4590;
      7'b0000001: n4591 = n4590;
      default: n4591 = n4590;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4592 = n3449;
      7'b0100000: n4592 = n3449;
      7'b0010000: n4592 = n3449;
      7'b0001000: n4592 = n3449;
      7'b0000100: n4592 = n3449;
      7'b0000010: n4592 = n3449;
      7'b0000001: n4592 = n3449;
      default: n4592 = n4568;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4593 = r[261:256]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4594 = n4511;
      7'b0100000: n4594 = n4593;
      7'b0010000: n4594 = n4593;
      7'b0001000: n4594 = n4593;
      7'b0000100: n4594 = n4593;
      7'b0000010: n4594 = n4593;
      7'b0000001: n4594 = n4593;
      default: n4594 = n4593;
    endcase
  /*# engine.vhdl:107:18 */
  assign n4595 = r[263:262]; // extract
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4596 = n4513;
      7'b0100000: n4596 = n4595;
      7'b0010000: n4596 = n4595;
      7'b0001000: n4596 = n4595;
      7'b0000100: n4596 = n4595;
      7'b0000010: n4596 = n4595;
      7'b0000001: n4596 = n4595;
      default: n4596 = n4595;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4597 = n4514;
      7'b0100000: n4597 = n4357;
      7'b0010000: n4597 = n3427;
      7'b0001000: n4597 = n3427;
      7'b0000100: n4597 = n4064;
      7'b0000010: n4597 = n3427;
      7'b0000001: n4597 = n3427;
      default: n4597 = n3427;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4598 = n3933;
      7'b0100000: n4598 = n4445;
      7'b0010000: n4598 = n3933;
      7'b0001000: n4598 = n4140;
      7'b0000100: n4598 = n3933;
      7'b0000010: n4598 = n3933;
      7'b0000001: n4598 = n3934;
      default: n4598 = n3933;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4600 = 1'b0;
      7'b0100000: n4600 = n4448;
      7'b0010000: n4600 = 1'b0;
      7'b0001000: n4600 = n4143;
      7'b0000100: n4600 = 1'b0;
      7'b0000010: n4600 = 1'b0;
      7'b0000001: n4600 = n3986;
      default: n4600 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4603 = 1'b0;
      7'b0100000: n4603 = 1'b0;
      7'b0010000: n4603 = n4306;
      7'b0001000: n4603 = 1'b0;
      7'b0000100: n4603 = 1'b0;
      7'b0000010: n4603 = n4056;
      7'b0000001: n4603 = 1'b0;
      default: n4603 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4610 = 8'b00000000;
      7'b0100000: n4610 = 8'b00000000;
      7'b0010000: n4610 = n4308;
      7'b0001000: n4610 = 8'b00000000;
      7'b0000100: n4610 = 8'b00000000;
      7'b0000010: n4610 = 8'b00000000;
      7'b0000001: n4610 = 8'b00000000;
      default: n4610 = 8'b00000000;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4612 = 8'b00000000;
      7'b0100000: n4612 = 8'b00000000;
      7'b0010000: n4612 = n4310;
      7'b0001000: n4612 = 8'b00000000;
      7'b0000100: n4612 = 8'b00000000;
      7'b0000010: n4612 = n4054;
      7'b0000001: n4612 = 8'b00000000;
      default: n4612 = 8'b00000000;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4614 = 1'b0;
      7'b0100000: n4614 = 1'b0;
      7'b0010000: n4614 = n4312;
      7'b0001000: n4614 = 1'b0;
      7'b0000100: n4614 = 1'b0;
      7'b0000010: n4614 = 1'b0;
      7'b0000001: n4614 = 1'b0;
      default: n4614 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4616 = 1'b0;
      7'b0100000: n4616 = 1'b0;
      7'b0010000: n4616 = n4314;
      7'b0001000: n4616 = 1'b0;
      7'b0000100: n4616 = 1'b0;
      7'b0000010: n4616 = 1'b0;
      7'b0000001: n4616 = 1'b0;
      default: n4616 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4618 = 32'b00000000000000000000000000000000;
      7'b0100000: n4618 = 32'b00000000000000000000000000000000;
      7'b0010000: n4618 = n4316;
      7'b0001000: n4618 = 32'b00000000000000000000000000000000;
      7'b0000100: n4618 = 32'b00000000000000000000000000000000;
      7'b0000010: n4618 = 32'b00000000000000000000000000000000;
      7'b0000001: n4618 = 32'b00000000000000000000000000000000;
      default: n4618 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4625 = n4518;
      7'b0100000: n4625 = n4451;
      7'b0010000: n4625 = 1'b0;
      7'b0001000: n4625 = n4147;
      7'b0000100: n4625 = 1'b0;
      7'b0000010: n4625 = 1'b0;
      7'b0000001: n4625 = 1'b0;
      default: n4625 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4628 = n4522;
      7'b0100000: n4628 = 1'b0;
      7'b0010000: n4628 = 1'b0;
      7'b0001000: n4628 = n4151;
      7'b0000100: n4628 = 1'b0;
      7'b0000010: n4628 = 1'b0;
      7'b0000001: n4628 = 1'b0;
      default: n4628 = 1'b0;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4630 = n4524;
      7'b0100000: n4630 = n4453;
      7'b0010000: n4630 = 5'b00000;
      7'b0001000: n4630 = n4153;
      7'b0000100: n4630 = 5'b00000;
      7'b0000010: n4630 = 5'b00000;
      7'b0000001: n4630 = 5'b00000;
      default: n4630 = 5'b00000;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4632 = n4526;
      7'b0100000: n4632 = n4455;
      7'b0010000: n4632 = 6'b000000;
      7'b0001000: n4632 = n4155;
      7'b0000100: n4632 = 6'b000000;
      7'b0000010: n4632 = 6'b000000;
      7'b0000001: n4632 = 6'b000000;
      default: n4632 = 6'b000000;
    endcase
  /*# engine.vhdl:246:17 */
  always @*
    case (n4569)
      7'b1000000: n4634 = n4528;
      7'b0100000: n4634 = n4457;
      7'b0010000: n4634 = 32'b00000000000000000000000000000000;
      7'b0001000: n4634 = n4157;
      7'b0000100: n4634 = 32'b00000000000000000000000000000000;
      7'b0000010: n4634 = 32'b00000000000000000000000000000000;
      7'b0000001: n4634 = 32'b00000000000000000000000000000000;
      default: n4634 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:432:46 */
  assign n4636 = {25'b0, n4632};  // uext
  /*# engine.vhdl:88:18 */
  assign n4642 = {1'b0, n4636};  // uext
  /*# engine.vhdl:88:18 */
  assign n4644 = $signed(n4642) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n4645 = {1'b0, n4636};  // uext
  /*# engine.vhdl:90:21 */
  assign n4647 = $signed(n4645) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n4649 = 32'b00000000000000000000000000000001 << n4636;
  /*# engine.vhdl:91:56 */
  assign n4651 = n4649 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n4653 = n4647 ? n4651 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n4655 = n4644 ? 32'b11111111111111111111111111111111 : n4653;
  /*# engine.vhdl:94:35 */
  assign n4657 = {26'b0, n4630};  // uext
  /*# engine.vhdl:433:46 */
  assign n4660 = {25'b0, n4632};  // uext
  /*# engine.vhdl:88:18 */
  assign n4666 = {1'b0, n4660};  // uext
  /*# engine.vhdl:88:18 */
  assign n4668 = $signed(n4666) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n4669 = {1'b0, n4660};  // uext
  /*# engine.vhdl:90:21 */
  assign n4671 = $signed(n4669) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n4673 = 32'b00000000000000000000000000000001 << n4660;
  /*# engine.vhdl:91:56 */
  assign n4675 = n4673 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n4677 = n4671 ? n4675 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n4679 = n4668 ? 32'b11111111111111111111111111111111 : n4677;
  /*# engine.vhdl:96:30 */
  assign n4681 = n4634 & n4679;
  /*# engine.vhdl:96:37 */
  assign n4682 = {26'b0, n4630};  // uext
  /*# engine.vhdl:435:58 */
  assign n4685 = {25'b0, n4632};  // uext
  /*# engine.vhdl:88:18 */
  assign n4691 = {1'b0, n4685};  // uext
  /*# engine.vhdl:88:18 */
  assign n4693 = $signed(n4691) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n4694 = {1'b0, n4685};  // uext
  /*# engine.vhdl:90:21 */
  assign n4696 = $signed(n4694) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n4698 = 32'b00000000000000000000000000000001 << n4685;
  /*# engine.vhdl:91:56 */
  assign n4700 = n4698 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n4702 = n4696 ? n4700 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n4704 = n4693 ? 32'b11111111111111111111111111111111 : n4702;
  /*# engine.vhdl:94:35 */
  assign n4706 = {26'b0, n4630};  // uext
  /*# engine.vhdl:435:39 */
  assign n4708 = ~n5213;
  /*# engine.vhdl:435:35 */
  assign n4709 = n3567 & n4708;
  /*# engine.vhdl:436:49 */
  assign n4711 = {25'b0, n4632};  // uext
  /*# engine.vhdl:88:18 */
  assign n4717 = {1'b0, n4711};  // uext
  /*# engine.vhdl:88:18 */
  assign n4719 = $signed(n4717) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n4720 = {1'b0, n4711};  // uext
  /*# engine.vhdl:90:21 */
  assign n4722 = $signed(n4720) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n4724 = 32'b00000000000000000000000000000001 << n4711;
  /*# engine.vhdl:91:56 */
  assign n4726 = n4724 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n4728 = n4722 ? n4726 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n4730 = n4719 ? 32'b11111111111111111111111111111111 : n4728;
  /*# engine.vhdl:96:30 */
  assign n4732 = n4634 & n4730;
  /*# engine.vhdl:96:37 */
  assign n4733 = {26'b0, n4630};  // uext
  /*# engine.vhdl:436:31 */
  assign n4735 = n4709 | n5218;
  /*# engine.vhdl:437:52 */
  assign n4737 = {25'b0, n4632};  // uext
  /*# engine.vhdl:88:18 */
  assign n4743 = {1'b0, n4737};  // uext
  /*# engine.vhdl:88:18 */
  assign n4745 = $signed(n4743) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:90:21 */
  assign n4746 = {1'b0, n4737};  // uext
  /*# engine.vhdl:90:21 */
  assign n4748 = $signed(n4746) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:91:18 */
  assign n4750 = 32'b00000000000000000000000000000001 << n4737;
  /*# engine.vhdl:91:56 */
  assign n4752 = n4750 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:90:9 */
  assign n4754 = n4748 ? n4752 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:88:9 */
  assign n4756 = n4745 ? 32'b11111111111111111111111111111111 : n4754;
  /*# engine.vhdl:94:35 */
  assign n4758 = {26'b0, n4630};  // uext
  /*# engine.vhdl:437:34 */
  assign n4760 = n3565 | n5223;
  /*# engine.vhdl:431:21 */
  assign n4761 = n4628 ? n3565 : n4760;
  /*# engine.vhdl:431:21 */
  assign n4762 = n4628 ? n3567 : n4735;
  /*# engine.vhdl:431:21 */
  assign n4764 = n4628 ? n5203 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:431:21 */
  assign n4766 = n4628 ? n5208 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:430:17 */
  assign n4767 = n4625 ? n4761 : n3565;
  /*# engine.vhdl:430:17 */
  assign n4768 = n4625 ? n4762 : n3567;
  /*# engine.vhdl:430:17 */
  assign n4770 = n4625 ? n4764 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:430:17 */
  assign n4772 = n4625 ? n4766 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:442:26 */
  assign n4773 = r[197:178]; // extract
  /*# engine.vhdl:442:31 */
  assign n4774 = {11'b0, n4773};  // uext
  /*# engine.vhdl:442:31 */
  assign n4776 = n4774 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:443:39 */
  assign n4777 = r[217:198]; // extract
  /*# engine.vhdl:443:46 */
  assign n4779 = n4777 + 20'b00000000000000000001;
  /*# engine.vhdl:444:30 */
  assign n4780 = r[217:198]; // extract
  /*# engine.vhdl:444:37 */
  assign n4782 = n4780 + 20'b00000000000000000001;
  /*# engine.vhdl:444:46 */
  assign n4783 = r[197:178]; // extract
  /*# engine.vhdl:444:41 */
  assign n4784 = $unsigned(n4782) >= $unsigned(n4783);
  /*# engine.vhdl:448:59 */
  assign n4788 = r[5:0]; // extract
  /*# engine.vhdl:448:69 */
  assign n4789 = n3327[45:40]; // extract
  /*# engine.vhdl:448:62 */
  assign n4790 = n4788 != n4789;
  /*# engine.vhdl:448:45 */
  assign n4791 = r[5:0]; // extract
  /*# engine.vhdl:448:48 */
  assign n4793 = n4791 + 6'b000001;
  /*# engine.vhdl:448:52 */
  assign n4794 = n4790 ? n4793 : n4795;
  /*# engine.vhdl:448:87 */
  assign n4795 = n3327[51:46]; // extract
  /*# engine.vhdl:444:25 */
  assign n4796 = {1'b1, 20'b00000000000000000000};
  /*# engine.vhdl:107:18 */
  assign n4797 = r[5:0]; // extract
  /*# engine.vhdl:442:21 */
  assign n4798 = n4803 ? n4794 : n4797;
  /*# engine.vhdl:107:18 */
  assign n4799 = {n4589, n4779};
  /*# engine.vhdl:444:25 */
  assign n4800 = n4784 ? n4796 : n4799;
  /*# engine.vhdl:441:17 */
  assign n4801 = n4824 ? 1'b0 : n4591;
  /*# engine.vhdl:442:21 */
  assign n4803 = n4784 & n4776;
  /*# engine.vhdl:107:18 */
  assign n4804 = {n4589, n4587};
  /*# engine.vhdl:442:21 */
  assign n4805 = n4776 ? n4800 : n4804;
  /*# engine.vhdl:442:21 */
  assign n4806 = n4784 & n4776;
  /*# engine.vhdl:455:29 */
  assign n4808 = r[5:0]; // extract
  /*# engine.vhdl:455:38 */
  assign n4809 = n3327[45:40]; // extract
  /*# engine.vhdl:455:32 */
  assign n4810 = n4808 == n4809;
  /*# engine.vhdl:456:37 */
  assign n4811 = n3327[51:46]; // extract
  /*# engine.vhdl:458:35 */
  assign n4812 = r[5:0]; // extract
  /*# engine.vhdl:458:38 */
  assign n4814 = n4812 + 6'b000001;
  /*# engine.vhdl:455:21 */
  assign n4815 = n4810 ? n4811 : n4814;
  /*# engine.vhdl:453:21 */
  assign n4816 = n4600 ? n4598 : n4815;
  /*# engine.vhdl:441:17 */
  assign n4817 = n4603 ? n4798 : n4816;
  /*# engine.vhdl:442:21 */
  assign n4818 = n4805[19:0]; // extract
  /*# engine.vhdl:441:17 */
  assign n4819 = n4603 ? n4818 : 20'b00000000000000000000;
  /*# engine.vhdl:442:21 */
  assign n4820 = n4805[20]; // extract
  /*# engine.vhdl:441:17 */
  assign n4821 = n4603 ? n4820 : n4589;
  /*# engine.vhdl:107:18 */
  assign n4822 = r[222:219]; // extract
  /*# engine.vhdl:441:17 */
  assign n4823 = n4603 ? n4822 : n3479;
  /*# engine.vhdl:441:17 */
  assign n4824 = n4806 & n4603;
  /*# engine.vhdl:205:13 */
  assign n4825 = {n4596, n4594, n4592, n4801, n4823, n4821, n4819, n4585, n4583, n4581, n4579, n4577, n4575, n4573, n4571, n4817};
  /*# engine.vhdl:205:13 */
  assign n4826 = n4825[218:0]; // extract
  /*# engine.vhdl:107:18 */
  assign n4827 = r[218:0]; // extract
  /*# engine.vhdl:205:13 */
  assign n4828 = n3463 ? n4827 : n4826;
  /*# engine.vhdl:205:13 */
  assign n4829 = n4825[222:219]; // extract
  /*# engine.vhdl:205:13 */
  assign n4830 = n3463 ? n3466 : n4829;
  /*# engine.vhdl:205:13 */
  assign n4831 = n4825[263:223]; // extract
  /*# engine.vhdl:107:18 */
  assign n4832 = r[223]; // extract
  /*# engine.vhdl:107:18 */
  assign n4833 = {n3450, n3449, n4832};
  /*# engine.vhdl:205:13 */
  assign n4834 = n3463 ? n4833 : n4831;
  /*# engine.vhdl:205:13 */
  assign n4835 = n3463 ? n3427 : n4597;
  /*# engine.vhdl:205:13 */
  assign n4851 = n3463 ? 32'b00000000000000000000000000000000 : n4767;
  /*# engine.vhdl:205:13 */
  assign n4853 = n3463 ? 32'b00000000000000000000000000000000 : n4768;
  /*# engine.vhdl:205:13 */
  assign n4855 = n3463 ? 32'b00000000000000000000000000000000 : n4770;
  /*# engine.vhdl:205:13 */
  assign n4857 = n3463 ? 32'b00000000000000000000000000000000 : n4772;
  /*# engine.vhdl:205:13 */
  assign n4859 = n3463 ? 8'b00000000 : n4610;
  /*# engine.vhdl:205:13 */
  assign n4861 = n3463 ? 8'b00000000 : n4612;
  /*# engine.vhdl:205:13 */
  assign n4863 = n3463 ? 1'b0 : n4614;
  /*# engine.vhdl:205:13 */
  assign n4865 = n3463 ? 1'b0 : n4616;
  /*# engine.vhdl:205:13 */
  assign n4867 = n3463 ? 32'b00000000000000000000000000000000 : n4618;
  /*# engine.vhdl:204:9 */
  assign n4889 = {n4834, n4830, n4828};
  /*# engine.vhdl:107:18 */
  assign n4890 = {n3450, n3449, n3451};
  /*# engine.vhdl:204:9 */
  assign n4891 = enable ? n4889 : n4890;
  /*# engine.vhdl:204:9 */
  assign n4892 = enable ? n4835 : n3427;
  /*# engine.vhdl:204:9 */
  assign n4908 = enable ? n4851 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:9 */
  assign n4911 = enable ? n4853 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:9 */
  assign n4914 = enable ? n4855 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:9 */
  assign n4917 = enable ? n4857 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:9 */
  assign n4920 = enable ? n4859 : 8'b00000000;
  /*# engine.vhdl:204:9 */
  assign n4923 = enable ? n4861 : 8'b00000000;
  /*# engine.vhdl:204:9 */
  assign n4926 = enable ? n4863 : 1'b0;
  /*# engine.vhdl:204:9 */
  assign n4929 = enable ? n4865 : 1'b0;
  /*# engine.vhdl:204:9 */
  assign n4932 = enable ? n4867 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:469:32 */
  assign n4960 = r[328:297]; // extract
  /*# engine.vhdl:471:25 */
  assign n4961 = r[427:425]; // extract
  /*# engine.vhdl:471:30 */
  assign n4963 = n4961 - 3'b001;
  /*# engine.vhdl:107:18 */
  assign n4964 = r[360:329]; // extract
  /*# engine.vhdl:467:9 */
  assign n4965 = n4926 ? n4960 : n4964;
  /*# engine.vhdl:107:18 */
  assign n4966 = r[427:425]; // extract
  /*# engine.vhdl:467:9 */
  assign n4967 = n4926 ? n4963 : n4966;
  /*# engine.vhdl:107:18 */
  assign n4969 = r[328:297]; // extract
  /*# engine.vhdl:107:18 */
  assign n4970 = r[430:428]; // extract
  /*# engine.vhdl:107:18 */
  assign n4971 = r[424:361]; // extract
  /*# engine.vhdl:107:18 */
  assign n4972 = {n4970, n4967, n4971, n4965, n4969, n4892, n3428, n4891};
  /*# engine.vhdl:473:32 */
  assign n4973 = n4972[427:425]; // extract
  /*# engine.vhdl:473:37 */
  assign n4974 = {28'b0, n4973};  // uext
  /*# engine.vhdl:473:37 */
  assign n4976 = $unsigned(n4974) < $unsigned(31'b0000000000000000000000000000010);
  /*# engine.vhdl:473:26 */
  assign n4977 = n4976 & tx_push;
  /*# engine.vhdl:107:18 */
  assign n4978 = {n4970, n4967, n4971, n4965, n4969, n4892, n3428, n4891};
  /*# engine.vhdl:474:31 */
  assign n4979 = n4978[427:425]; // extract
  /*# engine.vhdl:474:18 */
  assign n4981 = n4979[0];  // trunc
  /*# engine.vhdl:474:18 */
  assign n4983 = 1'b1 - n4981;
  /*# engine.vhdl:107:18 */
  assign n4985 = {n4965, n4969};
  /*# engine.vhdl:107:18 */
  assign n4987 = {n4970, n4967, n4971, n5230, n4892, n3428, n4891};
  /*# engine.vhdl:475:25 */
  assign n4988 = n4987[427:425]; // extract
  /*# engine.vhdl:475:30 */
  assign n4990 = n4988 + 3'b001;
  /*# engine.vhdl:107:18 */
  assign n4991 = {n4965, n4969};
  /*# engine.vhdl:473:9 */
  assign n4992 = n4977 ? n5230 : n4991;
  /*# engine.vhdl:473:9 */
  assign n4993 = n4977 ? n4990 : n4967;
  /*# engine.vhdl:477:31 */
  assign n4994 = r[430:428]; // extract
  /*# engine.vhdl:477:36 */
  assign n4995 = {28'b0, n4994};  // uext
  /*# engine.vhdl:477:36 */
  assign n4997 = n4995 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:477:25 */
  assign n4998 = n4997 & rx_pop;
  /*# engine.vhdl:479:32 */
  assign n4999 = r[392:361]; // extract
  /*# engine.vhdl:481:25 */
  assign n5000 = r[430:428]; // extract
  /*# engine.vhdl:481:30 */
  assign n5002 = n5000 - 3'b001;
  /*# engine.vhdl:107:18 */
  assign n5003 = r[424:393]; // extract
  /*# engine.vhdl:477:9 */
  assign n5004 = n4998 ? n4999 : n5003;
  /*# engine.vhdl:477:9 */
  assign n5005 = n4998 ? n5002 : n4970;
  /*# engine.vhdl:107:18 */
  assign n5006 = r[392:361]; // extract
  /*# engine.vhdl:107:18 */
  assign n5007 = {n5005, n4993, n5004, n5006, n4992, n4892, n3428, n4891};
  /*# engine.vhdl:484:31 */
  assign n5008 = n5007[430:428]; // extract
  /*# engine.vhdl:484:18 */
  assign n5010 = n5008[0];  // trunc
  /*# engine.vhdl:484:18 */
  assign n5012 = 1'b1 - n5010;
  /*# engine.vhdl:107:18 */
  assign n5014 = {n5004, n5006};
  /*# engine.vhdl:107:18 */
  assign n5016 = {n5005, n4993, n5237, n4992, n4892, n3428, n4891};
  /*# engine.vhdl:485:25 */
  assign n5017 = n5016[430:428]; // extract
  /*# engine.vhdl:485:30 */
  assign n5019 = n5017 + 3'b001;
  /*# engine.vhdl:107:18 */
  assign n5020 = {n5004, n5006};
  /*# engine.vhdl:483:9 */
  assign n5021 = n4929 ? n5237 : n5020;
  /*# engine.vhdl:483:9 */
  assign n5022 = n4929 ? n5019 : n5005;
  /*# engine.vhdl:491:23 */
  assign n5025 = r[360:297]; // extract
  /*# engine.vhdl:107:18 */
  assign n5027 = n5023[296:6]; // extract
  /*# engine.vhdl:491:39 */
  assign n5028 = r[427:425]; // extract
  /*# engine.vhdl:492:23 */
  assign n5031 = r[424:361]; // extract
  /*# engine.vhdl:492:39 */
  assign n5032 = r[430:428]; // extract
  /*# engine.vhdl:488:9 */
  assign n5033 = {n5032, n5028, n5031, n5025, n5027, start_pc};
  /*# engine.vhdl:107:18 */
  assign n5034 = {n5022, n4993, n5021, n4992, n4892, n3428, n4891};
  /*# engine.vhdl:488:9 */
  assign n5035 = restart ? n5033 : n5034;
  /*# engine.vhdl:504:22 */
  assign n5046 = ~rst_n;
  /*# engine.vhdl:504:13 */
  assign n5048 = n5046 ? 431'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000 : rin;
  /*# engine.vhdl:503:9 */
  always @(posedge clk)
    n5051 <= n5048;
  /*# engine.vhdl:182:20 */
  assign n5052 = vis[n3406 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:182:31 */
  assign n5053 = prev[n3406 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:183:22 */
  assign n5054 = vis[n3406 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:183:60 */
  assign n5055 = vis[n3406 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:217:39 */
  assign n5056 = n3484[n3493 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:218:21 */
  assign n5057 = n3497[1]; // extract
  /*# engine.vhdl:218:21 */
  assign n5058 = ~n5057;
  /*# engine.vhdl:218:21 */
  assign n5059 = n3497[0]; // extract
  /*# engine.vhdl:218:21 */
  assign n5060 = ~n5059;
  /*# engine.vhdl:218:21 */
  assign n5061 = n5058 & n5060;
  /*# engine.vhdl:218:21 */
  assign n5062 = n5058 & n5059;
  /*# engine.vhdl:218:21 */
  assign n5063 = n5057 & n5060;
  /*# engine.vhdl:218:21 */
  assign n5064 = n5057 & n5059;
  /*# engine.vhdl:218:21 */
  assign n5065 = n3484[0]; // extract
  /*# engine.vhdl:218:21 */
  assign n5066 = n5061 ? 1'b0 : n5065;
  /*# engine.vhdl:218:21 */
  assign n5067 = n3484[1]; // extract
  /*# engine.vhdl:218:21 */
  assign n5068 = n5062 ? 1'b0 : n5067;
  /*# engine.vhdl:218:21 */
  assign n5069 = n3484[2]; // extract
  /*# engine.vhdl:218:21 */
  assign n5070 = n5063 ? 1'b0 : n5069;
  /*# engine.vhdl:218:21 */
  assign n5071 = n3484[3]; // extract
  /*# engine.vhdl:218:21 */
  assign n5072 = n5064 ? 1'b0 : n5071;
  /*# engine.vhdl:218:21 */
  assign n5073 = {n5072, n5070, n5068, n5066};
  /*# engine.vhdl:94:20 */
  assign n5074 = n3532 << n3534;
  /*# engine.vhdl:94:20 */
  assign n5076 = 5'b00000 - n3510;
  /*# engine.vhdl:94:20 */
  assign n5077 = n3532 >> n5076;
  /*# engine.vhdl:94:20 */
  assign n5078 = n5074 | n5077;
  /*# engine.vhdl:96:16 */
  assign n5079 = n3561 << n3562;
  /*# engine.vhdl:96:16 */
  assign n5081 = 5'b00000 - n3537;
  /*# engine.vhdl:96:16 */
  assign n5082 = n3561 >> n5081;
  /*# engine.vhdl:96:16 */
  assign n5083 = n5079 | n5082;
  /*# engine.vhdl:225:26 */
  assign n5084 = vis >> n3569;
  /*# engine.vhdl:225:26 */
  assign n5086 = 5'b00000 - n3568;
  /*# engine.vhdl:225:26 */
  assign n5087 = vis << n5086;
  /*# engine.vhdl:225:26 */
  assign n5088 = n5084 | n5087;
  /*# engine.vhdl:256:51 */
  assign n5089 = vis[n3970 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:263:49 */
  assign n5090 = vis[n3993 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:264:49 */
  assign n5091 = n5088[n4001 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:266:46 */
  assign n5092 = irq_in[n3989 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:268:37 */
  assign n5093 = n3989[2]; // extract
  /*# engine.vhdl:268:37 */
  assign n5094 = ~n5093;
  /*# engine.vhdl:268:37 */
  assign n5095 = n3989[1]; // extract
  /*# engine.vhdl:268:37 */
  assign n5096 = ~n5095;
  /*# engine.vhdl:268:37 */
  assign n5097 = n5094 & n5096;
  /*# engine.vhdl:268:37 */
  assign n5098 = n5094 & n5095;
  /*# engine.vhdl:268:37 */
  assign n5099 = n5093 & n5096;
  /*# engine.vhdl:268:37 */
  assign n5100 = n5093 & n5095;
  /*# engine.vhdl:268:37 */
  assign n5101 = n3989[0]; // extract
  /*# engine.vhdl:268:37 */
  assign n5102 = ~n5101;
  /*# engine.vhdl:268:37 */
  assign n5103 = n5097 & n5102;
  /*# engine.vhdl:268:37 */
  assign n5104 = n5097 & n5101;
  /*# engine.vhdl:268:37 */
  assign n5105 = n5098 & n5102;
  /*# engine.vhdl:268:37 */
  assign n5106 = n5098 & n5101;
  /*# engine.vhdl:268:37 */
  assign n5107 = n5099 & n5102;
  /*# engine.vhdl:268:37 */
  assign n5108 = n5099 & n5101;
  /*# engine.vhdl:268:37 */
  assign n5109 = n5100 & n5102;
  /*# engine.vhdl:268:37 */
  assign n5110 = n5100 & n5101;
  /*# engine.vhdl:268:37 */
  assign n5111 = n4016[0]; // extract
  /*# engine.vhdl:268:37 */
  assign n5112 = n5103 ? 1'b1 : n5111;
  /*# engine.vhdl:268:37 */
  assign n5113 = n4016[1]; // extract
  /*# engine.vhdl:268:37 */
  assign n5114 = n5104 ? 1'b1 : n5113;
  /*# engine.vhdl:268:37 */
  assign n5115 = n4016[2]; // extract
  /*# engine.vhdl:268:37 */
  assign n5116 = n5105 ? 1'b1 : n5115;
  /*# engine.vhdl:268:37 */
  assign n5117 = n4016[3]; // extract
  /*# engine.vhdl:268:37 */
  assign n5118 = n5106 ? 1'b1 : n5117;
  /*# engine.vhdl:268:37 */
  assign n5119 = n4016[4]; // extract
  /*# engine.vhdl:268:37 */
  assign n5120 = n5107 ? 1'b1 : n5119;
  /*# engine.vhdl:268:37 */
  assign n5121 = n4016[5]; // extract
  /*# engine.vhdl:268:37 */
  assign n5122 = n5108 ? 1'b1 : n5121;
  /*# engine.vhdl:268:37 */
  assign n5123 = n4016[6]; // extract
  /*# engine.vhdl:268:37 */
  assign n5124 = n5109 ? 1'b1 : n5123;
  /*# engine.vhdl:268:37 */
  assign n5125 = n4016[7]; // extract
  /*# engine.vhdl:268:37 */
  assign n5126 = n5110 ? 1'b1 : n5125;
  /*# engine.vhdl:268:37 */
  assign n5127 = {n5126, n5124, n5122, n5120, n5118, n5116, n5114, n5112};
  /*# engine.vhdl:357:37 */
  assign n5128 = n4252[2]; // extract
  /*# engine.vhdl:357:37 */
  assign n5129 = ~n5128;
  /*# engine.vhdl:357:37 */
  assign n5130 = n4252[1]; // extract
  /*# engine.vhdl:357:37 */
  assign n5131 = ~n5130;
  /*# engine.vhdl:357:37 */
  assign n5132 = n5129 & n5131;
  /*# engine.vhdl:357:37 */
  assign n5133 = n5129 & n5130;
  /*# engine.vhdl:357:37 */
  assign n5134 = n5128 & n5131;
  /*# engine.vhdl:357:37 */
  assign n5135 = n5128 & n5130;
  /*# engine.vhdl:357:37 */
  assign n5136 = n4252[0]; // extract
  /*# engine.vhdl:357:37 */
  assign n5137 = ~n5136;
  /*# engine.vhdl:357:37 */
  assign n5138 = n5132 & n5137;
  /*# engine.vhdl:357:37 */
  assign n5139 = n5132 & n5136;
  /*# engine.vhdl:357:37 */
  assign n5140 = n5133 & n5137;
  /*# engine.vhdl:357:37 */
  assign n5141 = n5133 & n5136;
  /*# engine.vhdl:357:37 */
  assign n5142 = n5134 & n5137;
  /*# engine.vhdl:357:37 */
  assign n5143 = n5134 & n5136;
  /*# engine.vhdl:357:37 */
  assign n5144 = n5135 & n5137;
  /*# engine.vhdl:357:37 */
  assign n5145 = n5135 & n5136;
  /*# engine.vhdl:357:37 */
  assign n5146 = n4256[0]; // extract
  /*# engine.vhdl:357:37 */
  assign n5147 = n5138 ? 1'b1 : n5146;
  /*# engine.vhdl:357:37 */
  assign n5148 = n4256[1]; // extract
  /*# engine.vhdl:357:37 */
  assign n5149 = n5139 ? 1'b1 : n5148;
  /*# engine.vhdl:357:37 */
  assign n5150 = n4256[2]; // extract
  /*# engine.vhdl:357:37 */
  assign n5151 = n5140 ? 1'b1 : n5150;
  /*# engine.vhdl:357:37 */
  assign n5152 = n4256[3]; // extract
  /*# engine.vhdl:357:37 */
  assign n5153 = n5141 ? 1'b1 : n5152;
  /*# engine.vhdl:357:37 */
  assign n5154 = n4256[4]; // extract
  /*# engine.vhdl:357:37 */
  assign n5155 = n5142 ? 1'b1 : n5154;
  /*# engine.vhdl:357:37 */
  assign n5156 = n4256[5]; // extract
  /*# engine.vhdl:357:37 */
  assign n5157 = n5143 ? 1'b1 : n5156;
  /*# engine.vhdl:357:37 */
  assign n5158 = n4256[6]; // extract
  /*# engine.vhdl:357:37 */
  assign n5159 = n5144 ? 1'b1 : n5158;
  /*# engine.vhdl:357:37 */
  assign n5160 = n4256[7]; // extract
  /*# engine.vhdl:357:37 */
  assign n5161 = n5145 ? 1'b1 : n5160;
  /*# engine.vhdl:357:37 */
  assign n5162 = {n5161, n5159, n5157, n5155, n5153, n5151, n5149, n5147};
  /*# engine.vhdl:359:37 */
  assign n5163 = n4252[2]; // extract
  /*# engine.vhdl:359:37 */
  assign n5164 = ~n5163;
  /*# engine.vhdl:359:37 */
  assign n5165 = n4252[1]; // extract
  /*# engine.vhdl:359:37 */
  assign n5166 = ~n5165;
  /*# engine.vhdl:359:37 */
  assign n5167 = n5164 & n5166;
  /*# engine.vhdl:359:37 */
  assign n5168 = n5164 & n5165;
  /*# engine.vhdl:359:37 */
  assign n5169 = n5163 & n5166;
  /*# engine.vhdl:359:37 */
  assign n5170 = n5163 & n5165;
  /*# engine.vhdl:359:37 */
  assign n5171 = n4252[0]; // extract
  /*# engine.vhdl:359:37 */
  assign n5172 = ~n5171;
  /*# engine.vhdl:359:37 */
  assign n5173 = n5167 & n5172;
  /*# engine.vhdl:359:37 */
  assign n5174 = n5167 & n5171;
  /*# engine.vhdl:359:37 */
  assign n5175 = n5168 & n5172;
  /*# engine.vhdl:359:37 */
  assign n5176 = n5168 & n5171;
  /*# engine.vhdl:359:37 */
  assign n5177 = n5169 & n5172;
  /*# engine.vhdl:359:37 */
  assign n5178 = n5169 & n5171;
  /*# engine.vhdl:359:37 */
  assign n5179 = n5170 & n5172;
  /*# engine.vhdl:359:37 */
  assign n5180 = n5170 & n5171;
  /*# engine.vhdl:359:37 */
  assign n5181 = n4262[0]; // extract
  /*# engine.vhdl:359:37 */
  assign n5182 = n5173 ? 1'b1 : n5181;
  /*# engine.vhdl:359:37 */
  assign n5183 = n4262[1]; // extract
  /*# engine.vhdl:359:37 */
  assign n5184 = n5174 ? 1'b1 : n5183;
  /*# engine.vhdl:359:37 */
  assign n5185 = n4262[2]; // extract
  /*# engine.vhdl:359:37 */
  assign n5186 = n5175 ? 1'b1 : n5185;
  /*# engine.vhdl:359:37 */
  assign n5187 = n4262[3]; // extract
  /*# engine.vhdl:359:37 */
  assign n5188 = n5176 ? 1'b1 : n5187;
  /*# engine.vhdl:359:37 */
  assign n5189 = n4262[4]; // extract
  /*# engine.vhdl:359:37 */
  assign n5190 = n5177 ? 1'b1 : n5189;
  /*# engine.vhdl:359:37 */
  assign n5191 = n4262[5]; // extract
  /*# engine.vhdl:359:37 */
  assign n5192 = n5178 ? 1'b1 : n5191;
  /*# engine.vhdl:359:37 */
  assign n5193 = n4262[6]; // extract
  /*# engine.vhdl:359:37 */
  assign n5194 = n5179 ? 1'b1 : n5193;
  /*# engine.vhdl:359:37 */
  assign n5195 = n4262[7]; // extract
  /*# engine.vhdl:359:37 */
  assign n5196 = n5180 ? 1'b1 : n5195;
  /*# engine.vhdl:359:37 */
  assign n5197 = {n5196, n5194, n5192, n5190, n5188, n5186, n5184, n5182};
  /*# engine.vhdl:365:53 */
  assign n5198 = irq_in[n4252 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:94:20 */
  assign n5199 = n4655 << n4657;
  /*# engine.vhdl:94:20 */
  assign n5201 = 5'b00000 - n4630;
  /*# engine.vhdl:94:20 */
  assign n5202 = n4655 >> n5201;
  /*# engine.vhdl:94:20 */
  assign n5203 = n5199 | n5202;
  /*# engine.vhdl:96:16 */
  assign n5204 = n4681 << n4682;
  /*# engine.vhdl:96:16 */
  assign n5206 = 5'b00000 - n4630;
  /*# engine.vhdl:96:16 */
  assign n5207 = n4681 >> n5206;
  /*# engine.vhdl:96:16 */
  assign n5208 = n5204 | n5207;
  /*# engine.vhdl:94:20 */
  assign n5209 = n4704 << n4706;
  /*# engine.vhdl:94:20 */
  assign n5211 = 5'b00000 - n4630;
  /*# engine.vhdl:94:20 */
  assign n5212 = n4704 >> n5211;
  /*# engine.vhdl:94:20 */
  assign n5213 = n5209 | n5212;
  /*# engine.vhdl:96:16 */
  assign n5214 = n4732 << n4733;
  /*# engine.vhdl:96:16 */
  assign n5216 = 5'b00000 - n4630;
  /*# engine.vhdl:96:16 */
  assign n5217 = n4732 >> n5216;
  /*# engine.vhdl:96:16 */
  assign n5218 = n5214 | n5217;
  /*# engine.vhdl:94:20 */
  assign n5219 = n4756 << n4758;
  /*# engine.vhdl:94:20 */
  assign n5221 = 5'b00000 - n4630;
  /*# engine.vhdl:94:20 */
  assign n5222 = n4756 >> n5221;
  /*# engine.vhdl:94:20 */
  assign n5223 = n5219 | n5222;
  /*# engine.vhdl:474:13 */
  assign n5224 = n4983; // extract
  /*# engine.vhdl:474:13 */
  assign n5225 = ~n5224;
  /*# engine.vhdl:474:13 */
  assign n5226 = n4985[31:0]; // extract
  /*# engine.vhdl:474:13 */
  assign n5227 = n5225 ? tx_data : n5226;
  /*# engine.vhdl:474:13 */
  assign n5228 = n4985[63:32]; // extract
  /*# engine.vhdl:474:13 */
  assign n5229 = n5224 ? tx_data : n5228;
  /*# engine.vhdl:474:13 */
  assign n5230 = {n5229, n5227};
  /*# engine.vhdl:484:13 */
  assign n5231 = n5012; // extract
  /*# engine.vhdl:484:13 */
  assign n5232 = ~n5231;
  /*# engine.vhdl:484:13 */
  assign n5233 = n5014[31:0]; // extract
  /*# engine.vhdl:484:13 */
  assign n5234 = n5232 ? n4932 : n5233;
  /*# engine.vhdl:484:13 */
  assign n5235 = n5014[63:32]; // extract
  /*# engine.vhdl:484:13 */
  assign n5236 = n5231 ? n4932 : n5235;
  /*# engine.vhdl:484:13 */
  assign n5237 = {n5236, n5234};
endmodule

module prog_mem_Brtl
  (input  clk,
   input  we,
   input  [7:0] waddr,
   input  [15:0] wdata,
   input  [3:0] pair,
   input  [23:0] raddr,
   output [63:0] rdata);
  wire [2047:0] mem;
  wire [63:0] bank_q;
  wire [1:0] n2578;
  wire [1:0] n2581;
  wire [4:0] n2583;
  wire [4:0] n2586;
  wire [4:0] \rd[0]_a ;
  wire [15:0] \rd[0]_q ;
  wire [4:0] n2593;
  wire n2594;
  wire n2595;
  wire n2596;
  wire [4:0] n2597;
  wire [4:0] n2598;
  wire [4:0] n2601;
  wire [4:0] \rd[1]_a ;
  wire [15:0] \rd[1]_q ;
  wire [4:0] n2604;
  wire n2605;
  wire n2606;
  wire n2607;
  wire [4:0] n2608;
  wire [4:0] n2609;
  wire [4:0] n2612;
  wire [4:0] \rd[2]_a ;
  wire [15:0] \rd[2]_q ;
  wire [4:0] n2615;
  wire n2616;
  wire n2617;
  wire n2618;
  wire [4:0] n2619;
  wire [4:0] n2620;
  wire [4:0] n2623;
  wire [4:0] \rd[3]_a ;
  wire [15:0] \rd[3]_q ;
  wire [4:0] n2626;
  wire n2627;
  wire n2628;
  wire n2629;
  wire [4:0] n2630;
  wire [4:0] n2631;
  wire [4:0] n2634;
  wire [15:0] n2637;
  wire n2638;
  wire n2639;
  wire n2640;
  wire [15:0] n2641;
  wire [15:0] n2642;
  wire [15:0] n2643;
  wire n2644;
  wire n2645;
  wire n2646;
  wire [15:0] n2647;
  wire [15:0] n2648;
  wire [15:0] n2649;
  wire n2650;
  wire n2651;
  wire n2652;
  wire [15:0] n2653;
  wire [15:0] n2654;
  wire [15:0] n2655;
  wire n2656;
  wire n2657;
  wire n2658;
  wire [15:0] n2659;
  wire [15:0] n2660;
  wire [63:0] n2661;
  wire [63:0] n2662;
  reg [2047:0] n2664;
  wire [511:0] n2665;
  wire [15:0] n2666;
  wire [1023:0] n2667;
  wire [511:0] n2668;
  wire [15:0] n2669;
  wire [1535:0] n2670;
  wire [511:0] n2671;
  wire [15:0] n2672;
  wire [511:0] n2673;
  wire [15:0] n2674;
  wire [6:0] n2675;
  wire n2676;
  wire n2677;
  wire n2678;
  wire n2679;
  wire n2680;
  wire n2681;
  wire n2682;
  wire n2683;
  wire n2684;
  wire n2685;
  wire n2686;
  wire n2687;
  wire n2688;
  wire n2689;
  wire n2690;
  wire n2691;
  wire n2692;
  wire n2693;
  wire n2694;
  wire n2695;
  wire n2696;
  wire n2697;
  wire n2698;
  wire n2699;
  wire n2700;
  wire n2701;
  wire n2702;
  wire n2703;
  wire n2704;
  wire n2705;
  wire n2706;
  wire n2707;
  wire n2708;
  wire n2709;
  wire n2710;
  wire n2711;
  wire n2712;
  wire n2713;
  wire n2714;
  wire n2715;
  wire n2716;
  wire n2717;
  wire n2718;
  wire n2719;
  wire n2720;
  wire n2721;
  wire n2722;
  wire n2723;
  wire n2724;
  wire n2725;
  wire n2726;
  wire n2727;
  wire n2728;
  wire n2729;
  wire n2730;
  wire n2731;
  wire n2732;
  wire n2733;
  wire n2734;
  wire n2735;
  wire n2736;
  wire n2737;
  wire n2738;
  wire n2739;
  wire n2740;
  wire n2741;
  wire n2742;
  wire n2743;
  wire n2744;
  wire n2745;
  wire n2746;
  wire n2747;
  wire n2748;
  wire n2749;
  wire n2750;
  wire n2751;
  wire n2752;
  wire n2753;
  wire n2754;
  wire n2755;
  wire n2756;
  wire n2757;
  wire n2758;
  wire n2759;
  wire n2760;
  wire n2761;
  wire n2762;
  wire n2763;
  wire n2764;
  wire n2765;
  wire n2766;
  wire n2767;
  wire n2768;
  wire n2769;
  wire n2770;
  wire n2771;
  wire n2772;
  wire n2773;
  wire n2774;
  wire n2775;
  wire n2776;
  wire n2777;
  wire n2778;
  wire n2779;
  wire n2780;
  wire n2781;
  wire n2782;
  wire n2783;
  wire n2784;
  wire n2785;
  wire n2786;
  wire n2787;
  wire n2788;
  wire n2789;
  wire n2790;
  wire n2791;
  wire n2792;
  wire n2793;
  wire n2794;
  wire n2795;
  wire n2796;
  wire n2797;
  wire n2798;
  wire n2799;
  wire n2800;
  wire n2801;
  wire n2802;
  wire n2803;
  wire n2804;
  wire n2805;
  wire n2806;
  wire n2807;
  wire n2808;
  wire n2809;
  wire n2810;
  wire n2811;
  wire n2812;
  wire n2813;
  wire n2814;
  wire n2815;
  wire n2816;
  wire n2817;
  wire n2818;
  wire n2819;
  wire n2820;
  wire n2821;
  wire n2822;
  wire n2823;
  wire n2824;
  wire n2825;
  wire n2826;
  wire n2827;
  wire n2828;
  wire n2829;
  wire n2830;
  wire n2831;
  wire n2832;
  wire n2833;
  wire n2834;
  wire n2835;
  wire n2836;
  wire n2837;
  wire n2838;
  wire n2839;
  wire n2840;
  wire n2841;
  wire n2842;
  wire n2843;
  wire n2844;
  wire n2845;
  wire n2846;
  wire n2847;
  wire n2848;
  wire n2849;
  wire n2850;
  wire n2851;
  wire n2852;
  wire n2853;
  wire n2854;
  wire n2855;
  wire n2856;
  wire n2857;
  wire n2858;
  wire n2859;
  wire n2860;
  wire n2861;
  wire n2862;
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
  wire n2874;
  wire n2875;
  wire n2876;
  wire n2877;
  wire n2878;
  wire n2879;
  wire n2880;
  wire n2881;
  wire n2882;
  wire n2883;
  wire n2884;
  wire n2885;
  wire n2886;
  wire n2887;
  wire n2888;
  wire n2889;
  wire n2890;
  wire n2891;
  wire n2892;
  wire n2893;
  wire n2894;
  wire n2895;
  wire n2896;
  wire n2897;
  wire n2898;
  wire n2899;
  wire n2900;
  wire n2901;
  wire n2902;
  wire n2903;
  wire n2904;
  wire n2905;
  wire n2906;
  wire n2907;
  wire n2908;
  wire n2909;
  wire n2910;
  wire n2911;
  wire n2912;
  wire n2913;
  wire n2914;
  wire n2915;
  wire n2916;
  wire n2917;
  wire n2918;
  wire n2919;
  wire n2920;
  wire n2921;
  wire n2922;
  wire n2923;
  wire n2924;
  wire n2925;
  wire n2926;
  wire n2927;
  wire n2928;
  wire n2929;
  wire n2930;
  wire n2931;
  wire n2932;
  wire n2933;
  wire n2934;
  wire n2935;
  wire n2936;
  wire n2937;
  wire n2938;
  wire n2939;
  wire n2940;
  wire n2941;
  wire [15:0] n2942;
  wire n2943;
  wire [15:0] n2944;
  wire [15:0] n2945;
  wire n2946;
  wire [15:0] n2947;
  wire [15:0] n2948;
  wire n2949;
  wire [15:0] n2950;
  wire [15:0] n2951;
  wire n2952;
  wire [15:0] n2953;
  wire [15:0] n2954;
  wire n2955;
  wire [15:0] n2956;
  wire [15:0] n2957;
  wire n2958;
  wire [15:0] n2959;
  wire [15:0] n2960;
  wire n2961;
  wire [15:0] n2962;
  wire [15:0] n2963;
  wire n2964;
  wire [15:0] n2965;
  wire [15:0] n2966;
  wire n2967;
  wire [15:0] n2968;
  wire [15:0] n2969;
  wire n2970;
  wire [15:0] n2971;
  wire [15:0] n2972;
  wire n2973;
  wire [15:0] n2974;
  wire [15:0] n2975;
  wire n2976;
  wire [15:0] n2977;
  wire [15:0] n2978;
  wire n2979;
  wire [15:0] n2980;
  wire [15:0] n2981;
  wire n2982;
  wire [15:0] n2983;
  wire [15:0] n2984;
  wire n2985;
  wire [15:0] n2986;
  wire [15:0] n2987;
  wire n2988;
  wire [15:0] n2989;
  wire [15:0] n2990;
  wire n2991;
  wire [15:0] n2992;
  wire [15:0] n2993;
  wire n2994;
  wire [15:0] n2995;
  wire [15:0] n2996;
  wire n2997;
  wire [15:0] n2998;
  wire [15:0] n2999;
  wire n3000;
  wire [15:0] n3001;
  wire [15:0] n3002;
  wire n3003;
  wire [15:0] n3004;
  wire [15:0] n3005;
  wire n3006;
  wire [15:0] n3007;
  wire [15:0] n3008;
  wire n3009;
  wire [15:0] n3010;
  wire [15:0] n3011;
  wire n3012;
  wire [15:0] n3013;
  wire [15:0] n3014;
  wire n3015;
  wire [15:0] n3016;
  wire [15:0] n3017;
  wire n3018;
  wire [15:0] n3019;
  wire [15:0] n3020;
  wire n3021;
  wire [15:0] n3022;
  wire [15:0] n3023;
  wire n3024;
  wire [15:0] n3025;
  wire [15:0] n3026;
  wire n3027;
  wire [15:0] n3028;
  wire [15:0] n3029;
  wire n3030;
  wire [15:0] n3031;
  wire [15:0] n3032;
  wire n3033;
  wire [15:0] n3034;
  wire [15:0] n3035;
  wire n3036;
  wire [15:0] n3037;
  wire [15:0] n3038;
  wire n3039;
  wire [15:0] n3040;
  wire [15:0] n3041;
  wire n3042;
  wire [15:0] n3043;
  wire [15:0] n3044;
  wire n3045;
  wire [15:0] n3046;
  wire [15:0] n3047;
  wire n3048;
  wire [15:0] n3049;
  wire [15:0] n3050;
  wire n3051;
  wire [15:0] n3052;
  wire [15:0] n3053;
  wire n3054;
  wire [15:0] n3055;
  wire [15:0] n3056;
  wire n3057;
  wire [15:0] n3058;
  wire [15:0] n3059;
  wire n3060;
  wire [15:0] n3061;
  wire [15:0] n3062;
  wire n3063;
  wire [15:0] n3064;
  wire [15:0] n3065;
  wire n3066;
  wire [15:0] n3067;
  wire [15:0] n3068;
  wire n3069;
  wire [15:0] n3070;
  wire [15:0] n3071;
  wire n3072;
  wire [15:0] n3073;
  wire [15:0] n3074;
  wire n3075;
  wire [15:0] n3076;
  wire [15:0] n3077;
  wire n3078;
  wire [15:0] n3079;
  wire [15:0] n3080;
  wire n3081;
  wire [15:0] n3082;
  wire [15:0] n3083;
  wire n3084;
  wire [15:0] n3085;
  wire [15:0] n3086;
  wire n3087;
  wire [15:0] n3088;
  wire [15:0] n3089;
  wire n3090;
  wire [15:0] n3091;
  wire [15:0] n3092;
  wire n3093;
  wire [15:0] n3094;
  wire [15:0] n3095;
  wire n3096;
  wire [15:0] n3097;
  wire [15:0] n3098;
  wire n3099;
  wire [15:0] n3100;
  wire [15:0] n3101;
  wire n3102;
  wire [15:0] n3103;
  wire [15:0] n3104;
  wire n3105;
  wire [15:0] n3106;
  wire [15:0] n3107;
  wire n3108;
  wire [15:0] n3109;
  wire [15:0] n3110;
  wire n3111;
  wire [15:0] n3112;
  wire [15:0] n3113;
  wire n3114;
  wire [15:0] n3115;
  wire [15:0] n3116;
  wire n3117;
  wire [15:0] n3118;
  wire [15:0] n3119;
  wire n3120;
  wire [15:0] n3121;
  wire [15:0] n3122;
  wire n3123;
  wire [15:0] n3124;
  wire [15:0] n3125;
  wire n3126;
  wire [15:0] n3127;
  wire [15:0] n3128;
  wire n3129;
  wire [15:0] n3130;
  wire [15:0] n3131;
  wire n3132;
  wire [15:0] n3133;
  wire [15:0] n3134;
  wire n3135;
  wire [15:0] n3136;
  wire [15:0] n3137;
  wire n3138;
  wire [15:0] n3139;
  wire [15:0] n3140;
  wire n3141;
  wire [15:0] n3142;
  wire [15:0] n3143;
  wire n3144;
  wire [15:0] n3145;
  wire [15:0] n3146;
  wire n3147;
  wire [15:0] n3148;
  wire [15:0] n3149;
  wire n3150;
  wire [15:0] n3151;
  wire [15:0] n3152;
  wire n3153;
  wire [15:0] n3154;
  wire [15:0] n3155;
  wire n3156;
  wire [15:0] n3157;
  wire [15:0] n3158;
  wire n3159;
  wire [15:0] n3160;
  wire [15:0] n3161;
  wire n3162;
  wire [15:0] n3163;
  wire [15:0] n3164;
  wire n3165;
  wire [15:0] n3166;
  wire [15:0] n3167;
  wire n3168;
  wire [15:0] n3169;
  wire [15:0] n3170;
  wire n3171;
  wire [15:0] n3172;
  wire [15:0] n3173;
  wire n3174;
  wire [15:0] n3175;
  wire [15:0] n3176;
  wire n3177;
  wire [15:0] n3178;
  wire [15:0] n3179;
  wire n3180;
  wire [15:0] n3181;
  wire [15:0] n3182;
  wire n3183;
  wire [15:0] n3184;
  wire [15:0] n3185;
  wire n3186;
  wire [15:0] n3187;
  wire [15:0] n3188;
  wire n3189;
  wire [15:0] n3190;
  wire [15:0] n3191;
  wire n3192;
  wire [15:0] n3193;
  wire [15:0] n3194;
  wire n3195;
  wire [15:0] n3196;
  wire [15:0] n3197;
  wire n3198;
  wire [15:0] n3199;
  wire [15:0] n3200;
  wire n3201;
  wire [15:0] n3202;
  wire [15:0] n3203;
  wire n3204;
  wire [15:0] n3205;
  wire [15:0] n3206;
  wire n3207;
  wire [15:0] n3208;
  wire [15:0] n3209;
  wire n3210;
  wire [15:0] n3211;
  wire [15:0] n3212;
  wire n3213;
  wire [15:0] n3214;
  wire [15:0] n3215;
  wire n3216;
  wire [15:0] n3217;
  wire [15:0] n3218;
  wire n3219;
  wire [15:0] n3220;
  wire [15:0] n3221;
  wire n3222;
  wire [15:0] n3223;
  wire [15:0] n3224;
  wire n3225;
  wire [15:0] n3226;
  wire [15:0] n3227;
  wire n3228;
  wire [15:0] n3229;
  wire [15:0] n3230;
  wire n3231;
  wire [15:0] n3232;
  wire [15:0] n3233;
  wire n3234;
  wire [15:0] n3235;
  wire [15:0] n3236;
  wire n3237;
  wire [15:0] n3238;
  wire [15:0] n3239;
  wire n3240;
  wire [15:0] n3241;
  wire [15:0] n3242;
  wire n3243;
  wire [15:0] n3244;
  wire [15:0] n3245;
  wire n3246;
  wire [15:0] n3247;
  wire [15:0] n3248;
  wire n3249;
  wire [15:0] n3250;
  wire [15:0] n3251;
  wire n3252;
  wire [15:0] n3253;
  wire [15:0] n3254;
  wire n3255;
  wire [15:0] n3256;
  wire [15:0] n3257;
  wire n3258;
  wire [15:0] n3259;
  wire [15:0] n3260;
  wire n3261;
  wire [15:0] n3262;
  wire [15:0] n3263;
  wire n3264;
  wire [15:0] n3265;
  wire [15:0] n3266;
  wire n3267;
  wire [15:0] n3268;
  wire [15:0] n3269;
  wire n3270;
  wire [15:0] n3271;
  wire [15:0] n3272;
  wire n3273;
  wire [15:0] n3274;
  wire [15:0] n3275;
  wire n3276;
  wire [15:0] n3277;
  wire [15:0] n3278;
  wire n3279;
  wire [15:0] n3280;
  wire [15:0] n3281;
  wire n3282;
  wire [15:0] n3283;
  wire [15:0] n3284;
  wire n3285;
  wire [15:0] n3286;
  wire [15:0] n3287;
  wire n3288;
  wire [15:0] n3289;
  wire [15:0] n3290;
  wire n3291;
  wire [15:0] n3292;
  wire [15:0] n3293;
  wire n3294;
  wire [15:0] n3295;
  wire [15:0] n3296;
  wire n3297;
  wire [15:0] n3298;
  wire [15:0] n3299;
  wire n3300;
  wire [15:0] n3301;
  wire [15:0] n3302;
  wire n3303;
  wire [15:0] n3304;
  wire [15:0] n3305;
  wire n3306;
  wire [15:0] n3307;
  wire [15:0] n3308;
  wire n3309;
  wire [15:0] n3310;
  wire [15:0] n3311;
  wire n3312;
  wire [15:0] n3313;
  wire [15:0] n3314;
  wire n3315;
  wire [15:0] n3316;
  wire [15:0] n3317;
  wire n3318;
  wire [15:0] n3319;
  wire [15:0] n3320;
  wire n3321;
  wire [15:0] n3322;
  wire [15:0] n3323;
  wire n3324;
  wire [15:0] n3325;
  wire [2047:0] n3326;
  assign rdata = n2662; //(module output)
  /*# prog_mem.vhdl:26:12 */
  assign mem = n2664; // (signal)
  /*# prog_mem.vhdl:27:12 */
  assign bank_q = n2661; // (signal)
  /*# prog_mem.vhdl:33:37 */
  assign n2578 = waddr[7:6]; // extract
  /*# prog_mem.vhdl:33:21 */
  assign n2581 = 2'b11 - n2578;
  /*# prog_mem.vhdl:33:68 */
  assign n2583 = waddr[4:0]; // extract
  /*# prog_mem.vhdl:33:52 */
  assign n2586 = 5'b11111 - n2583;
  /*# prog_mem.vhdl:42:16 */
  assign \rd[0]_a  = n2597; // (signal)
  /*# prog_mem.vhdl:43:16 */
  assign \rd[0]_q  = n2666; // (signal)
  /*# prog_mem.vhdl:45:23 */
  assign n2593 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:45:54 */
  assign n2594 = pair[3]; // extract
  /*# prog_mem.vhdl:45:78 */
  assign n2595 = raddr[5]; // extract
  /*# prog_mem.vhdl:45:65 */
  assign n2596 = n2595 & n2594;
  /*# prog_mem.vhdl:45:45 */
  assign n2597 = n2596 ? n2593 : n2598;
  /*# prog_mem.vhdl:46:27 */
  assign n2598 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2601 = 5'b11111 - \rd[0]_a ;
  /*# prog_mem.vhdl:42:16 */
  assign \rd[1]_a  = n2608; // (signal)
  /*# prog_mem.vhdl:43:16 */
  assign \rd[1]_q  = n2669; // (signal)
  /*# prog_mem.vhdl:45:23 */
  assign n2604 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:45:54 */
  assign n2605 = pair[0]; // extract
  /*# prog_mem.vhdl:45:78 */
  assign n2606 = raddr[23]; // extract
  /*# prog_mem.vhdl:45:65 */
  assign n2607 = n2606 & n2605;
  /*# prog_mem.vhdl:45:45 */
  assign n2608 = n2607 ? n2604 : n2609;
  /*# prog_mem.vhdl:46:27 */
  assign n2609 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2612 = 5'b11111 - \rd[1]_a ;
  /*# prog_mem.vhdl:42:16 */
  assign \rd[2]_a  = n2619; // (signal)
  /*# prog_mem.vhdl:43:16 */
  assign \rd[2]_q  = n2672; // (signal)
  /*# prog_mem.vhdl:45:23 */
  assign n2615 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:45:54 */
  assign n2616 = pair[1]; // extract
  /*# prog_mem.vhdl:45:78 */
  assign n2617 = raddr[17]; // extract
  /*# prog_mem.vhdl:45:65 */
  assign n2618 = n2617 & n2616;
  /*# prog_mem.vhdl:45:45 */
  assign n2619 = n2618 ? n2615 : n2620;
  /*# prog_mem.vhdl:46:27 */
  assign n2620 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2623 = 5'b11111 - \rd[2]_a ;
  /*# prog_mem.vhdl:42:16 */
  assign \rd[3]_a  = n2630; // (signal)
  /*# prog_mem.vhdl:43:16 */
  assign \rd[3]_q  = n2674; // (signal)
  /*# prog_mem.vhdl:45:23 */
  assign n2626 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:45:54 */
  assign n2627 = pair[2]; // extract
  /*# prog_mem.vhdl:45:78 */
  assign n2628 = raddr[11]; // extract
  /*# prog_mem.vhdl:45:65 */
  assign n2629 = n2628 & n2627;
  /*# prog_mem.vhdl:45:45 */
  assign n2630 = n2629 ? n2626 : n2631;
  /*# prog_mem.vhdl:46:27 */
  assign n2631 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2634 = 5'b11111 - \rd[3]_a ;
  /*# prog_mem.vhdl:52:27 */
  assign n2637 = bank_q[47:32]; // extract
  /*# prog_mem.vhdl:52:58 */
  assign n2638 = pair[0]; // extract
  /*# prog_mem.vhdl:52:80 */
  assign n2639 = raddr[23]; // extract
  /*# prog_mem.vhdl:52:68 */
  assign n2640 = n2639 & n2638;
  /*# prog_mem.vhdl:52:49 */
  assign n2641 = n2640 ? n2637 : n2642;
  /*# prog_mem.vhdl:53:32 */
  assign n2642 = bank_q[63:48]; // extract
  /*# prog_mem.vhdl:52:27 */
  assign n2643 = bank_q[31:16]; // extract
  /*# prog_mem.vhdl:52:58 */
  assign n2644 = pair[1]; // extract
  /*# prog_mem.vhdl:52:80 */
  assign n2645 = raddr[17]; // extract
  /*# prog_mem.vhdl:52:68 */
  assign n2646 = n2645 & n2644;
  /*# prog_mem.vhdl:52:49 */
  assign n2647 = n2646 ? n2643 : n2648;
  /*# prog_mem.vhdl:53:32 */
  assign n2648 = bank_q[47:32]; // extract
  /*# prog_mem.vhdl:52:27 */
  assign n2649 = bank_q[15:0]; // extract
  /*# prog_mem.vhdl:52:58 */
  assign n2650 = pair[2]; // extract
  /*# prog_mem.vhdl:52:80 */
  assign n2651 = raddr[11]; // extract
  /*# prog_mem.vhdl:52:68 */
  assign n2652 = n2651 & n2650;
  /*# prog_mem.vhdl:52:49 */
  assign n2653 = n2652 ? n2649 : n2654;
  /*# prog_mem.vhdl:53:32 */
  assign n2654 = bank_q[31:16]; // extract
  /*# prog_mem.vhdl:52:27 */
  assign n2655 = bank_q[63:48]; // extract
  /*# prog_mem.vhdl:52:58 */
  assign n2656 = pair[3]; // extract
  /*# prog_mem.vhdl:52:80 */
  assign n2657 = raddr[5]; // extract
  /*# prog_mem.vhdl:52:68 */
  assign n2658 = n2657 & n2656;
  /*# prog_mem.vhdl:52:49 */
  assign n2659 = n2658 ? n2655 : n2660;
  /*# prog_mem.vhdl:53:32 */
  assign n2660 = bank_q[15:0]; // extract
  /*# prog_mem.vhdl:27:12 */
  assign n2661 = {\rd[0]_q , \rd[1]_q , \rd[2]_q , \rd[3]_q };
  /*# prog_mem.vhdl:19:9 */
  assign n2662 = {n2641, n2647, n2653, n2659};
  /*# prog_mem.vhdl:31:9 */
  always @(posedge clk)
    n2664 <= n3326;
  /*# prog_mem.vhdl:47:20 */
  assign n2665 = mem[2047:1536]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2666 = n2665[n2601 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:47:20 */
  assign n2667 = mem[2047:1024]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2668 = n2667[511:0];  // trunc
  /*# prog_mem.vhdl:47:21 */
  assign n2669 = n2668[n2612 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:47:20 */
  assign n2670 = mem[2047:512]; // extract
  /*# prog_mem.vhdl:47:21 */
  assign n2671 = n2670[511:0];  // trunc
  /*# prog_mem.vhdl:47:21 */
  assign n2672 = n2671[n2623 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:47:21 */
  assign n2673 = mem[511:0];  // trunc
  /*# prog_mem.vhdl:47:21 */
  assign n2674 = n2673[n2634 * 16 +: 16]; //(Bmux)
  /*# prog_mem.vhdl:33:21 */
  assign n2675 = {n2581, n2586};
  /*# prog_mem.vhdl:33:17 */
  assign n2676 = n2675[6]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2677 = ~n2676;
  /*# prog_mem.vhdl:33:17 */
  assign n2678 = n2675[5]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2679 = ~n2678;
  /*# prog_mem.vhdl:33:17 */
  assign n2680 = n2677 & n2679;
  /*# prog_mem.vhdl:33:17 */
  assign n2681 = n2677 & n2678;
  /*# prog_mem.vhdl:33:17 */
  assign n2682 = n2676 & n2679;
  /*# prog_mem.vhdl:33:17 */
  assign n2683 = n2676 & n2678;
  /*# prog_mem.vhdl:33:17 */
  assign n2684 = n2675[4]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2685 = ~n2684;
  /*# prog_mem.vhdl:33:17 */
  assign n2686 = n2680 & n2685;
  /*# prog_mem.vhdl:33:17 */
  assign n2687 = n2680 & n2684;
  /*# prog_mem.vhdl:33:17 */
  assign n2688 = n2681 & n2685;
  /*# prog_mem.vhdl:33:17 */
  assign n2689 = n2681 & n2684;
  /*# prog_mem.vhdl:33:17 */
  assign n2690 = n2682 & n2685;
  /*# prog_mem.vhdl:33:17 */
  assign n2691 = n2682 & n2684;
  /*# prog_mem.vhdl:33:17 */
  assign n2692 = n2683 & n2685;
  /*# prog_mem.vhdl:33:17 */
  assign n2693 = n2683 & n2684;
  /*# prog_mem.vhdl:33:17 */
  assign n2694 = n2675[3]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2695 = ~n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2696 = n2686 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2697 = n2686 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2698 = n2687 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2699 = n2687 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2700 = n2688 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2701 = n2688 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2702 = n2689 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2703 = n2689 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2704 = n2690 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2705 = n2690 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2706 = n2691 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2707 = n2691 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2708 = n2692 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2709 = n2692 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2710 = n2693 & n2695;
  /*# prog_mem.vhdl:33:17 */
  assign n2711 = n2693 & n2694;
  /*# prog_mem.vhdl:33:17 */
  assign n2712 = n2675[2]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2713 = ~n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2714 = n2696 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2715 = n2696 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2716 = n2697 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2717 = n2697 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2718 = n2698 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2719 = n2698 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2720 = n2699 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2721 = n2699 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2722 = n2700 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2723 = n2700 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2724 = n2701 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2725 = n2701 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2726 = n2702 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2727 = n2702 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2728 = n2703 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2729 = n2703 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2730 = n2704 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2731 = n2704 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2732 = n2705 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2733 = n2705 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2734 = n2706 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2735 = n2706 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2736 = n2707 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2737 = n2707 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2738 = n2708 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2739 = n2708 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2740 = n2709 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2741 = n2709 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2742 = n2710 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2743 = n2710 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2744 = n2711 & n2713;
  /*# prog_mem.vhdl:33:17 */
  assign n2745 = n2711 & n2712;
  /*# prog_mem.vhdl:33:17 */
  assign n2746 = n2675[1]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2747 = ~n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2748 = n2714 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2749 = n2714 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2750 = n2715 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2751 = n2715 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2752 = n2716 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2753 = n2716 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2754 = n2717 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2755 = n2717 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2756 = n2718 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2757 = n2718 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2758 = n2719 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2759 = n2719 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2760 = n2720 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2761 = n2720 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2762 = n2721 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2763 = n2721 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2764 = n2722 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2765 = n2722 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2766 = n2723 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2767 = n2723 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2768 = n2724 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2769 = n2724 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2770 = n2725 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2771 = n2725 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2772 = n2726 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2773 = n2726 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2774 = n2727 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2775 = n2727 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2776 = n2728 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2777 = n2728 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2778 = n2729 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2779 = n2729 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2780 = n2730 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2781 = n2730 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2782 = n2731 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2783 = n2731 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2784 = n2732 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2785 = n2732 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2786 = n2733 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2787 = n2733 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2788 = n2734 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2789 = n2734 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2790 = n2735 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2791 = n2735 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2792 = n2736 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2793 = n2736 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2794 = n2737 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2795 = n2737 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2796 = n2738 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2797 = n2738 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2798 = n2739 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2799 = n2739 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2800 = n2740 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2801 = n2740 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2802 = n2741 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2803 = n2741 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2804 = n2742 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2805 = n2742 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2806 = n2743 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2807 = n2743 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2808 = n2744 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2809 = n2744 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2810 = n2745 & n2747;
  /*# prog_mem.vhdl:33:17 */
  assign n2811 = n2745 & n2746;
  /*# prog_mem.vhdl:33:17 */
  assign n2812 = n2675[0]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2813 = ~n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2814 = n2748 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2815 = n2748 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2816 = n2749 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2817 = n2749 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2818 = n2750 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2819 = n2750 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2820 = n2751 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2821 = n2751 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2822 = n2752 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2823 = n2752 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2824 = n2753 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2825 = n2753 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2826 = n2754 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2827 = n2754 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2828 = n2755 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2829 = n2755 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2830 = n2756 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2831 = n2756 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2832 = n2757 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2833 = n2757 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2834 = n2758 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2835 = n2758 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2836 = n2759 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2837 = n2759 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2838 = n2760 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2839 = n2760 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2840 = n2761 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2841 = n2761 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2842 = n2762 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2843 = n2762 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2844 = n2763 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2845 = n2763 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2846 = n2764 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2847 = n2764 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2848 = n2765 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2849 = n2765 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2850 = n2766 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2851 = n2766 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2852 = n2767 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2853 = n2767 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2854 = n2768 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2855 = n2768 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2856 = n2769 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2857 = n2769 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2858 = n2770 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2859 = n2770 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2860 = n2771 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2861 = n2771 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2862 = n2772 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2863 = n2772 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2864 = n2773 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2865 = n2773 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2866 = n2774 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2867 = n2774 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2868 = n2775 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2869 = n2775 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2870 = n2776 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2871 = n2776 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2872 = n2777 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2873 = n2777 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2874 = n2778 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2875 = n2778 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2876 = n2779 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2877 = n2779 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2878 = n2780 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2879 = n2780 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2880 = n2781 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2881 = n2781 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2882 = n2782 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2883 = n2782 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2884 = n2783 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2885 = n2783 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2886 = n2784 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2887 = n2784 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2888 = n2785 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2889 = n2785 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2890 = n2786 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2891 = n2786 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2892 = n2787 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2893 = n2787 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2894 = n2788 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2895 = n2788 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2896 = n2789 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2897 = n2789 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2898 = n2790 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2899 = n2790 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2900 = n2791 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2901 = n2791 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2902 = n2792 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2903 = n2792 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2904 = n2793 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2905 = n2793 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2906 = n2794 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2907 = n2794 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2908 = n2795 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2909 = n2795 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2910 = n2796 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2911 = n2796 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2912 = n2797 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2913 = n2797 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2914 = n2798 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2915 = n2798 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2916 = n2799 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2917 = n2799 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2918 = n2800 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2919 = n2800 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2920 = n2801 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2921 = n2801 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2922 = n2802 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2923 = n2802 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2924 = n2803 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2925 = n2803 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2926 = n2804 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2927 = n2804 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2928 = n2805 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2929 = n2805 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2930 = n2806 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2931 = n2806 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2932 = n2807 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2933 = n2807 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2934 = n2808 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2935 = n2808 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2936 = n2809 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2937 = n2809 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2938 = n2810 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2939 = n2810 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2940 = n2811 & n2813;
  /*# prog_mem.vhdl:33:17 */
  assign n2941 = n2811 & n2812;
  /*# prog_mem.vhdl:33:17 */
  assign n2942 = mem[15:0]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2943 = n2814 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2944 = n2943 ? wdata : n2942;
  /*# prog_mem.vhdl:33:17 */
  assign n2945 = mem[31:16]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2946 = n2815 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2947 = n2946 ? wdata : n2945;
  /*# prog_mem.vhdl:33:17 */
  assign n2948 = mem[47:32]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2949 = n2816 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2950 = n2949 ? wdata : n2948;
  /*# prog_mem.vhdl:33:17 */
  assign n2951 = mem[63:48]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2952 = n2817 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2953 = n2952 ? wdata : n2951;
  /*# prog_mem.vhdl:33:17 */
  assign n2954 = mem[79:64]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2955 = n2818 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2956 = n2955 ? wdata : n2954;
  /*# prog_mem.vhdl:33:17 */
  assign n2957 = mem[95:80]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2958 = n2819 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2959 = n2958 ? wdata : n2957;
  /*# prog_mem.vhdl:33:17 */
  assign n2960 = mem[111:96]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2961 = n2820 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2962 = n2961 ? wdata : n2960;
  /*# prog_mem.vhdl:33:17 */
  assign n2963 = mem[127:112]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2964 = n2821 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2965 = n2964 ? wdata : n2963;
  /*# prog_mem.vhdl:33:17 */
  assign n2966 = mem[143:128]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2967 = n2822 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2968 = n2967 ? wdata : n2966;
  /*# prog_mem.vhdl:33:17 */
  assign n2969 = mem[159:144]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2970 = n2823 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2971 = n2970 ? wdata : n2969;
  /*# prog_mem.vhdl:33:17 */
  assign n2972 = mem[175:160]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2973 = n2824 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2974 = n2973 ? wdata : n2972;
  /*# prog_mem.vhdl:33:17 */
  assign n2975 = mem[191:176]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2976 = n2825 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2977 = n2976 ? wdata : n2975;
  /*# prog_mem.vhdl:33:17 */
  assign n2978 = mem[207:192]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2979 = n2826 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2980 = n2979 ? wdata : n2978;
  /*# prog_mem.vhdl:33:17 */
  assign n2981 = mem[223:208]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2982 = n2827 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2983 = n2982 ? wdata : n2981;
  /*# prog_mem.vhdl:33:17 */
  assign n2984 = mem[239:224]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2985 = n2828 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2986 = n2985 ? wdata : n2984;
  /*# prog_mem.vhdl:33:17 */
  assign n2987 = mem[255:240]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2988 = n2829 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2989 = n2988 ? wdata : n2987;
  /*# prog_mem.vhdl:33:17 */
  assign n2990 = mem[271:256]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2991 = n2830 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2992 = n2991 ? wdata : n2990;
  /*# prog_mem.vhdl:33:17 */
  assign n2993 = mem[287:272]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2994 = n2831 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2995 = n2994 ? wdata : n2993;
  /*# prog_mem.vhdl:33:17 */
  assign n2996 = mem[303:288]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n2997 = n2832 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n2998 = n2997 ? wdata : n2996;
  /*# prog_mem.vhdl:33:17 */
  assign n2999 = mem[319:304]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3000 = n2833 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3001 = n3000 ? wdata : n2999;
  /*# prog_mem.vhdl:33:17 */
  assign n3002 = mem[335:320]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3003 = n2834 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3004 = n3003 ? wdata : n3002;
  /*# prog_mem.vhdl:33:17 */
  assign n3005 = mem[351:336]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3006 = n2835 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3007 = n3006 ? wdata : n3005;
  /*# prog_mem.vhdl:33:17 */
  assign n3008 = mem[367:352]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3009 = n2836 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3010 = n3009 ? wdata : n3008;
  /*# prog_mem.vhdl:33:17 */
  assign n3011 = mem[383:368]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3012 = n2837 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3013 = n3012 ? wdata : n3011;
  /*# prog_mem.vhdl:33:17 */
  assign n3014 = mem[399:384]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3015 = n2838 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3016 = n3015 ? wdata : n3014;
  /*# prog_mem.vhdl:33:17 */
  assign n3017 = mem[415:400]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3018 = n2839 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3019 = n3018 ? wdata : n3017;
  /*# prog_mem.vhdl:33:17 */
  assign n3020 = mem[431:416]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3021 = n2840 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3022 = n3021 ? wdata : n3020;
  /*# prog_mem.vhdl:33:17 */
  assign n3023 = mem[447:432]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3024 = n2841 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3025 = n3024 ? wdata : n3023;
  /*# prog_mem.vhdl:33:17 */
  assign n3026 = mem[463:448]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3027 = n2842 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3028 = n3027 ? wdata : n3026;
  /*# prog_mem.vhdl:33:17 */
  assign n3029 = mem[479:464]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3030 = n2843 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3031 = n3030 ? wdata : n3029;
  /*# prog_mem.vhdl:33:17 */
  assign n3032 = mem[495:480]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3033 = n2844 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3034 = n3033 ? wdata : n3032;
  /*# prog_mem.vhdl:33:17 */
  assign n3035 = mem[511:496]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3036 = n2845 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3037 = n3036 ? wdata : n3035;
  /*# prog_mem.vhdl:33:17 */
  assign n3038 = mem[527:512]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3039 = n2846 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3040 = n3039 ? wdata : n3038;
  /*# prog_mem.vhdl:33:17 */
  assign n3041 = mem[543:528]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3042 = n2847 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3043 = n3042 ? wdata : n3041;
  /*# prog_mem.vhdl:33:17 */
  assign n3044 = mem[559:544]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3045 = n2848 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3046 = n3045 ? wdata : n3044;
  /*# prog_mem.vhdl:33:17 */
  assign n3047 = mem[575:560]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3048 = n2849 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3049 = n3048 ? wdata : n3047;
  /*# prog_mem.vhdl:33:17 */
  assign n3050 = mem[591:576]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3051 = n2850 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3052 = n3051 ? wdata : n3050;
  /*# prog_mem.vhdl:33:17 */
  assign n3053 = mem[607:592]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3054 = n2851 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3055 = n3054 ? wdata : n3053;
  /*# prog_mem.vhdl:33:17 */
  assign n3056 = mem[623:608]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3057 = n2852 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3058 = n3057 ? wdata : n3056;
  /*# prog_mem.vhdl:33:17 */
  assign n3059 = mem[639:624]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3060 = n2853 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3061 = n3060 ? wdata : n3059;
  /*# prog_mem.vhdl:33:17 */
  assign n3062 = mem[655:640]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3063 = n2854 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3064 = n3063 ? wdata : n3062;
  /*# prog_mem.vhdl:33:17 */
  assign n3065 = mem[671:656]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3066 = n2855 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3067 = n3066 ? wdata : n3065;
  /*# prog_mem.vhdl:33:17 */
  assign n3068 = mem[687:672]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3069 = n2856 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3070 = n3069 ? wdata : n3068;
  /*# prog_mem.vhdl:33:17 */
  assign n3071 = mem[703:688]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3072 = n2857 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3073 = n3072 ? wdata : n3071;
  /*# prog_mem.vhdl:33:17 */
  assign n3074 = mem[719:704]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3075 = n2858 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3076 = n3075 ? wdata : n3074;
  /*# prog_mem.vhdl:33:17 */
  assign n3077 = mem[735:720]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3078 = n2859 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3079 = n3078 ? wdata : n3077;
  /*# prog_mem.vhdl:33:17 */
  assign n3080 = mem[751:736]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3081 = n2860 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3082 = n3081 ? wdata : n3080;
  /*# prog_mem.vhdl:33:17 */
  assign n3083 = mem[767:752]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3084 = n2861 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3085 = n3084 ? wdata : n3083;
  /*# prog_mem.vhdl:33:17 */
  assign n3086 = mem[783:768]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3087 = n2862 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3088 = n3087 ? wdata : n3086;
  /*# prog_mem.vhdl:33:17 */
  assign n3089 = mem[799:784]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3090 = n2863 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3091 = n3090 ? wdata : n3089;
  /*# prog_mem.vhdl:33:17 */
  assign n3092 = mem[815:800]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3093 = n2864 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3094 = n3093 ? wdata : n3092;
  /*# prog_mem.vhdl:33:17 */
  assign n3095 = mem[831:816]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3096 = n2865 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3097 = n3096 ? wdata : n3095;
  /*# prog_mem.vhdl:33:17 */
  assign n3098 = mem[847:832]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3099 = n2866 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3100 = n3099 ? wdata : n3098;
  /*# prog_mem.vhdl:33:17 */
  assign n3101 = mem[863:848]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3102 = n2867 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3103 = n3102 ? wdata : n3101;
  /*# prog_mem.vhdl:33:17 */
  assign n3104 = mem[879:864]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3105 = n2868 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3106 = n3105 ? wdata : n3104;
  /*# prog_mem.vhdl:33:17 */
  assign n3107 = mem[895:880]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3108 = n2869 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3109 = n3108 ? wdata : n3107;
  /*# prog_mem.vhdl:33:17 */
  assign n3110 = mem[911:896]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3111 = n2870 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3112 = n3111 ? wdata : n3110;
  /*# prog_mem.vhdl:33:17 */
  assign n3113 = mem[927:912]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3114 = n2871 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3115 = n3114 ? wdata : n3113;
  /*# prog_mem.vhdl:33:17 */
  assign n3116 = mem[943:928]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3117 = n2872 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3118 = n3117 ? wdata : n3116;
  /*# prog_mem.vhdl:33:17 */
  assign n3119 = mem[959:944]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3120 = n2873 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3121 = n3120 ? wdata : n3119;
  /*# prog_mem.vhdl:33:17 */
  assign n3122 = mem[975:960]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3123 = n2874 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3124 = n3123 ? wdata : n3122;
  /*# prog_mem.vhdl:33:17 */
  assign n3125 = mem[991:976]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3126 = n2875 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3127 = n3126 ? wdata : n3125;
  /*# prog_mem.vhdl:33:17 */
  assign n3128 = mem[1007:992]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3129 = n2876 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3130 = n3129 ? wdata : n3128;
  /*# prog_mem.vhdl:33:17 */
  assign n3131 = mem[1023:1008]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3132 = n2877 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3133 = n3132 ? wdata : n3131;
  /*# prog_mem.vhdl:33:17 */
  assign n3134 = mem[1039:1024]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3135 = n2878 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3136 = n3135 ? wdata : n3134;
  /*# prog_mem.vhdl:33:17 */
  assign n3137 = mem[1055:1040]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3138 = n2879 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3139 = n3138 ? wdata : n3137;
  /*# prog_mem.vhdl:33:17 */
  assign n3140 = mem[1071:1056]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3141 = n2880 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3142 = n3141 ? wdata : n3140;
  /*# prog_mem.vhdl:33:17 */
  assign n3143 = mem[1087:1072]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3144 = n2881 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3145 = n3144 ? wdata : n3143;
  /*# prog_mem.vhdl:33:17 */
  assign n3146 = mem[1103:1088]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3147 = n2882 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3148 = n3147 ? wdata : n3146;
  /*# prog_mem.vhdl:33:17 */
  assign n3149 = mem[1119:1104]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3150 = n2883 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3151 = n3150 ? wdata : n3149;
  /*# prog_mem.vhdl:33:17 */
  assign n3152 = mem[1135:1120]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3153 = n2884 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3154 = n3153 ? wdata : n3152;
  /*# prog_mem.vhdl:33:17 */
  assign n3155 = mem[1151:1136]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3156 = n2885 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3157 = n3156 ? wdata : n3155;
  /*# prog_mem.vhdl:33:17 */
  assign n3158 = mem[1167:1152]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3159 = n2886 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3160 = n3159 ? wdata : n3158;
  /*# prog_mem.vhdl:33:17 */
  assign n3161 = mem[1183:1168]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3162 = n2887 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3163 = n3162 ? wdata : n3161;
  /*# prog_mem.vhdl:33:17 */
  assign n3164 = mem[1199:1184]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3165 = n2888 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3166 = n3165 ? wdata : n3164;
  /*# prog_mem.vhdl:33:17 */
  assign n3167 = mem[1215:1200]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3168 = n2889 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3169 = n3168 ? wdata : n3167;
  /*# prog_mem.vhdl:33:17 */
  assign n3170 = mem[1231:1216]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3171 = n2890 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3172 = n3171 ? wdata : n3170;
  /*# prog_mem.vhdl:33:17 */
  assign n3173 = mem[1247:1232]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3174 = n2891 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3175 = n3174 ? wdata : n3173;
  /*# prog_mem.vhdl:33:17 */
  assign n3176 = mem[1263:1248]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3177 = n2892 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3178 = n3177 ? wdata : n3176;
  /*# prog_mem.vhdl:33:17 */
  assign n3179 = mem[1279:1264]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3180 = n2893 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3181 = n3180 ? wdata : n3179;
  /*# prog_mem.vhdl:33:17 */
  assign n3182 = mem[1295:1280]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3183 = n2894 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3184 = n3183 ? wdata : n3182;
  /*# prog_mem.vhdl:33:17 */
  assign n3185 = mem[1311:1296]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3186 = n2895 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3187 = n3186 ? wdata : n3185;
  /*# prog_mem.vhdl:33:17 */
  assign n3188 = mem[1327:1312]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3189 = n2896 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3190 = n3189 ? wdata : n3188;
  /*# prog_mem.vhdl:33:17 */
  assign n3191 = mem[1343:1328]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3192 = n2897 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3193 = n3192 ? wdata : n3191;
  /*# prog_mem.vhdl:33:17 */
  assign n3194 = mem[1359:1344]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3195 = n2898 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3196 = n3195 ? wdata : n3194;
  /*# prog_mem.vhdl:33:17 */
  assign n3197 = mem[1375:1360]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3198 = n2899 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3199 = n3198 ? wdata : n3197;
  /*# prog_mem.vhdl:33:17 */
  assign n3200 = mem[1391:1376]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3201 = n2900 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3202 = n3201 ? wdata : n3200;
  /*# prog_mem.vhdl:33:17 */
  assign n3203 = mem[1407:1392]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3204 = n2901 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3205 = n3204 ? wdata : n3203;
  /*# prog_mem.vhdl:33:17 */
  assign n3206 = mem[1423:1408]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3207 = n2902 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3208 = n3207 ? wdata : n3206;
  /*# prog_mem.vhdl:33:17 */
  assign n3209 = mem[1439:1424]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3210 = n2903 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3211 = n3210 ? wdata : n3209;
  /*# prog_mem.vhdl:33:17 */
  assign n3212 = mem[1455:1440]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3213 = n2904 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3214 = n3213 ? wdata : n3212;
  /*# prog_mem.vhdl:33:17 */
  assign n3215 = mem[1471:1456]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3216 = n2905 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3217 = n3216 ? wdata : n3215;
  /*# prog_mem.vhdl:33:17 */
  assign n3218 = mem[1487:1472]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3219 = n2906 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3220 = n3219 ? wdata : n3218;
  /*# prog_mem.vhdl:33:17 */
  assign n3221 = mem[1503:1488]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3222 = n2907 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3223 = n3222 ? wdata : n3221;
  /*# prog_mem.vhdl:33:17 */
  assign n3224 = mem[1519:1504]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3225 = n2908 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3226 = n3225 ? wdata : n3224;
  /*# prog_mem.vhdl:33:17 */
  assign n3227 = mem[1535:1520]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3228 = n2909 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3229 = n3228 ? wdata : n3227;
  /*# prog_mem.vhdl:33:17 */
  assign n3230 = mem[1551:1536]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3231 = n2910 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3232 = n3231 ? wdata : n3230;
  /*# prog_mem.vhdl:33:17 */
  assign n3233 = mem[1567:1552]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3234 = n2911 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3235 = n3234 ? wdata : n3233;
  /*# prog_mem.vhdl:33:17 */
  assign n3236 = mem[1583:1568]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3237 = n2912 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3238 = n3237 ? wdata : n3236;
  /*# prog_mem.vhdl:33:17 */
  assign n3239 = mem[1599:1584]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3240 = n2913 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3241 = n3240 ? wdata : n3239;
  /*# prog_mem.vhdl:33:17 */
  assign n3242 = mem[1615:1600]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3243 = n2914 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3244 = n3243 ? wdata : n3242;
  /*# prog_mem.vhdl:33:17 */
  assign n3245 = mem[1631:1616]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3246 = n2915 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3247 = n3246 ? wdata : n3245;
  /*# prog_mem.vhdl:33:17 */
  assign n3248 = mem[1647:1632]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3249 = n2916 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3250 = n3249 ? wdata : n3248;
  /*# prog_mem.vhdl:33:17 */
  assign n3251 = mem[1663:1648]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3252 = n2917 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3253 = n3252 ? wdata : n3251;
  /*# prog_mem.vhdl:33:17 */
  assign n3254 = mem[1679:1664]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3255 = n2918 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3256 = n3255 ? wdata : n3254;
  /*# prog_mem.vhdl:33:17 */
  assign n3257 = mem[1695:1680]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3258 = n2919 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3259 = n3258 ? wdata : n3257;
  /*# prog_mem.vhdl:33:17 */
  assign n3260 = mem[1711:1696]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3261 = n2920 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3262 = n3261 ? wdata : n3260;
  /*# prog_mem.vhdl:33:17 */
  assign n3263 = mem[1727:1712]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3264 = n2921 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3265 = n3264 ? wdata : n3263;
  /*# prog_mem.vhdl:33:17 */
  assign n3266 = mem[1743:1728]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3267 = n2922 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3268 = n3267 ? wdata : n3266;
  /*# prog_mem.vhdl:33:17 */
  assign n3269 = mem[1759:1744]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3270 = n2923 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3271 = n3270 ? wdata : n3269;
  /*# prog_mem.vhdl:33:17 */
  assign n3272 = mem[1775:1760]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3273 = n2924 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3274 = n3273 ? wdata : n3272;
  /*# prog_mem.vhdl:33:17 */
  assign n3275 = mem[1791:1776]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3276 = n2925 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3277 = n3276 ? wdata : n3275;
  /*# prog_mem.vhdl:33:17 */
  assign n3278 = mem[1807:1792]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3279 = n2926 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3280 = n3279 ? wdata : n3278;
  /*# prog_mem.vhdl:33:17 */
  assign n3281 = mem[1823:1808]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3282 = n2927 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3283 = n3282 ? wdata : n3281;
  /*# prog_mem.vhdl:33:17 */
  assign n3284 = mem[1839:1824]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3285 = n2928 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3286 = n3285 ? wdata : n3284;
  /*# prog_mem.vhdl:33:17 */
  assign n3287 = mem[1855:1840]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3288 = n2929 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3289 = n3288 ? wdata : n3287;
  /*# prog_mem.vhdl:33:17 */
  assign n3290 = mem[1871:1856]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3291 = n2930 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3292 = n3291 ? wdata : n3290;
  /*# prog_mem.vhdl:33:17 */
  assign n3293 = mem[1887:1872]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3294 = n2931 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3295 = n3294 ? wdata : n3293;
  /*# prog_mem.vhdl:33:17 */
  assign n3296 = mem[1903:1888]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3297 = n2932 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3298 = n3297 ? wdata : n3296;
  /*# prog_mem.vhdl:33:17 */
  assign n3299 = mem[1919:1904]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3300 = n2933 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3301 = n3300 ? wdata : n3299;
  /*# prog_mem.vhdl:33:17 */
  assign n3302 = mem[1935:1920]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3303 = n2934 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3304 = n3303 ? wdata : n3302;
  /*# prog_mem.vhdl:33:17 */
  assign n3305 = mem[1951:1936]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3306 = n2935 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3307 = n3306 ? wdata : n3305;
  /*# prog_mem.vhdl:33:17 */
  assign n3308 = mem[1967:1952]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3309 = n2936 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3310 = n3309 ? wdata : n3308;
  /*# prog_mem.vhdl:33:17 */
  assign n3311 = mem[1983:1968]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3312 = n2937 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3313 = n3312 ? wdata : n3311;
  /*# prog_mem.vhdl:33:17 */
  assign n3314 = mem[1999:1984]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3315 = n2938 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3316 = n3315 ? wdata : n3314;
  /*# prog_mem.vhdl:33:17 */
  assign n3317 = mem[2015:2000]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3318 = n2939 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3319 = n3318 ? wdata : n3317;
  /*# prog_mem.vhdl:33:17 */
  assign n3320 = mem[2031:2016]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3321 = n2940 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3322 = n3321 ? wdata : n3320;
  /*# prog_mem.vhdl:33:17 */
  assign n3323 = mem[2047:2032]; // extract
  /*# prog_mem.vhdl:33:17 */
  assign n3324 = n2941 & we;
  /*# prog_mem.vhdl:33:17 */
  assign n3325 = n3324 ? wdata : n3323;
  /*# prog_mem.vhdl:33:17 */
  assign n3326 = {n3325, n3322, n3319, n3316, n3313, n3310, n3307, n3304, n3301, n3298, n3295, n3292, n3289, n3286, n3283, n3280, n3277, n3274, n3271, n3268, n3265, n3262, n3259, n3256, n3253, n3250, n3247, n3244, n3241, n3238, n3235, n3232, n3229, n3226, n3223, n3220, n3217, n3214, n3211, n3208, n3205, n3202, n3199, n3196, n3193, n3190, n3187, n3184, n3181, n3178, n3175, n3172, n3169, n3166, n3163, n3160, n3157, n3154, n3151, n3148, n3145, n3142, n3139, n3136, n3133, n3130, n3127, n3124, n3121, n3118, n3115, n3112, n3109, n3106, n3103, n3100, n3097, n3094, n3091, n3088, n3085, n3082, n3079, n3076, n3073, n3070, n3067, n3064, n3061, n3058, n3055, n3052, n3049, n3046, n3043, n3040, n3037, n3034, n3031, n3028, n3025, n3022, n3019, n3016, n3013, n3010, n3007, n3004, n3001, n2998, n2995, n2992, n2989, n2986, n2983, n2980, n2977, n2974, n2971, n2968, n2965, n2962, n2959, n2956, n2953, n2950, n2947, n2944};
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
  wire n2428;
  wire [1:0] n2435;
  wire [2:0] n2436;
  wire [1:0] n2437;
  wire [2:0] n2438;
  wire [1:0] n2439;
  wire [2:0] n2440;
  wire [1:0] n2441;
  wire [2:0] n2442;
  wire n2443;
  wire [15:0] n2446;
  wire [15:0] n2447;
  wire n2448;
  wire n2449;
  wire n2450;
  wire n2451;
  wire n2452;
  wire n2453;
  wire n2454;
  wire n2455;
  wire n2456;
  wire n2457;
  wire n2458;
  wire [14:0] n2459;
  wire n2460;
  wire [15:0] n2461;
  wire [5:0] n2463;
  wire [30:0] n2464;
  wire n2465;
  wire n2467;
  wire [7:0] n2468;
  wire n2470;
  wire [7:0] n2471;
  wire n2473;
  wire n2474;
  wire [15:0] n2475;
  wire [5:0] n2477;
  wire n2480;
  wire n2482;
  wire n2484;
  wire [4:0] n2485;
  reg [15:0] n2486;
  reg [5:0] n2488;
  reg n2489;
  wire [7:0] n2490;
  reg [7:0] n2491;
  wire [7:0] n2492;
  reg [7:0] n2493;
  reg n2495;
  reg n2497;
  wire [30:0] n2498;
  wire n2500;
  wire n2501;
  wire [15:0] n2503;
  wire [14:0] n2504;
  wire [15:0] n2506;
  wire [15:0] n2507;
  wire [15:0] n2508;
  wire n2511;
  wire [15:0] n2512;
  wire n2513;
  wire n2515;
  wire [15:0] n2516;
  wire [5:0] n2517;
  wire [15:0] n2518;
  wire [15:0] n2519;
  wire n2520;
  wire [15:0] n2521;
  wire [15:0] n2522;
  wire n2524;
  wire n2525;
  wire [15:0] n2527;
  wire [5:0] n2529;
  wire [15:0] n2530;
  wire [15:0] n2532;
  wire n2534;
  wire [15:0] n2535;
  wire n2537;
  wire n2540;
  reg [15:0] n2560;
  reg [2:0] n2561;
  reg [2:0] n2562;
  reg [2:0] n2563;
  reg [5:0] n2564;
  reg [15:0] n2565;
  reg [15:0] n2566;
  reg n2567;
  reg [15:0] n2568;
  reg [2:0] n2569;
  wire [15:0] n2570;
  reg [15:0] n2571;
  reg n2572;
  reg n2573;
  assign miso = n2428; //(module output)
  assign bus_addr = addr; //(module output)
  assign bus_wdat = n2560; //(module output)
  assign bus_we = we; //(module output)
  assign bus_re = re; //(module output)
  /*# host_spi.vhdl:27:12 */
  assign sck_s = n2561; // (signal)
  /*# host_spi.vhdl:27:19 */
  assign mosi_s = n2562; // (signal)
  /*# host_spi.vhdl:27:27 */
  assign cs_s = n2563; // (signal)
  /*# host_spi.vhdl:28:12 */
  assign bits = n2564; // (signal)
  /*# host_spi.vhdl:29:12 */
  assign sh_in = n2565; // (signal)
  /*# host_spi.vhdl:30:12 */
  assign sh_out = n2566; // (signal)
  /*# host_spi.vhdl:31:12 */
  assign rd = n2567; // (signal)
  /*# host_spi.vhdl:32:12 */
  assign addr = n2568; // (signal)
  /*# host_spi.vhdl:33:12 */
  assign fetch = n2569; // (signal)
  /*# host_spi.vhdl:34:12 */
  assign word = n2571; // (signal)
  /*# host_spi.vhdl:35:12 */
  assign we = n2572; // (signal)
  /*# host_spi.vhdl:35:16 */
  assign re = n2573; // (signal)
  /*# host_spi.vhdl:40:23 */
  assign n2428 = sh_out[15]; // extract
  /*# host_spi.vhdl:47:28 */
  assign n2435 = sck_s[1:0]; // extract
  /*# host_spi.vhdl:47:41 */
  assign n2436 = {n2435, sck};
  /*# host_spi.vhdl:48:29 */
  assign n2437 = mosi_s[1:0]; // extract
  /*# host_spi.vhdl:48:42 */
  assign n2438 = {n2437, mosi};
  /*# host_spi.vhdl:49:27 */
  assign n2439 = cs_s[1:0]; // extract
  /*# host_spi.vhdl:49:40 */
  assign n2440 = {n2439, cs_n};
  /*# host_spi.vhdl:52:28 */
  assign n2441 = fetch[1:0]; // extract
  /*# host_spi.vhdl:52:41 */
  assign n2442 = {n2441, re};
  /*# host_spi.vhdl:54:21 */
  assign n2443 = fetch[1]; // extract
  /*# host_spi.vhdl:59:30 */
  assign n2446 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:58:13 */
  assign n2447 = we ? n2446 : addr;
  /*# host_spi.vhdl:62:26 */
  assign n2448 = sck_s[2]; // extract
  /*# host_spi.vhdl:62:30 */
  assign n2449 = ~n2448;
  /*# host_spi.vhdl:62:45 */
  assign n2450 = sck_s[1]; // extract
  /*# host_spi.vhdl:62:36 */
  assign n2451 = n2450 & n2449;
  /*# host_spi.vhdl:63:26 */
  assign n2452 = sck_s[2]; // extract
  /*# host_spi.vhdl:63:45 */
  assign n2453 = sck_s[1]; // extract
  /*# host_spi.vhdl:63:49 */
  assign n2454 = ~n2453;
  /*# host_spi.vhdl:63:36 */
  assign n2455 = n2454 & n2452;
  /*# host_spi.vhdl:65:22 */
  assign n2456 = ~rst_n;
  /*# host_spi.vhdl:65:35 */
  assign n2457 = cs_s[1]; // extract
  /*# host_spi.vhdl:65:28 */
  assign n2458 = n2456 | n2457;
  /*# host_spi.vhdl:70:31 */
  assign n2459 = sh_in[14:0]; // extract
  /*# host_spi.vhdl:70:53 */
  assign n2460 = mosi_s[1]; // extract
  /*# host_spi.vhdl:70:45 */
  assign n2461 = {n2459, n2460};
  /*# host_spi.vhdl:72:31 */
  assign n2463 = bits + 6'b000001;
  /*# host_spi.vhdl:73:22 */
  assign n2464 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:75:34 */
  assign n2465 = n2461[7]; // extract
  /*# host_spi.vhdl:74:21 */
  assign n2467 = n2464 == 31'b0000000000000000000000000000111;
  /*# host_spi.vhdl:77:58 */
  assign n2468 = n2461[7:0]; // extract
  /*# host_spi.vhdl:76:21 */
  assign n2470 = n2464 == 31'b0000000000000000000000000001111;
  /*# host_spi.vhdl:79:57 */
  assign n2471 = n2461[7:0]; // extract
  /*# host_spi.vhdl:78:21 */
  assign n2473 = n2464 == 31'b0000000000000000000000000010111;
  /*# host_spi.vhdl:82:31 */
  assign n2474 = ~rd;
  /*# host_spi.vhdl:82:25 */
  assign n2475 = n2474 ? n2461 : n2560;
  /*# host_spi.vhdl:82:25 */
  assign n2477 = n2474 ? 6'b011000 : n2463;
  /*# host_spi.vhdl:82:25 */
  assign n2480 = n2474 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:81:21 */
  assign n2482 = n2464 == 31'b0000000000000000000000000100111;
  /*# host_spi.vhdl:87:21 */
  assign n2484 = n2464 == 31'b0000000000000000000000000101111;
  /*# host_spi.vhdl:73:17 */
  assign n2485 = {n2484, n2482, n2473, n2470, n2467};
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2486 = n2560;
      5'b01000: n2486 = n2475;
      5'b00100: n2486 = n2560;
      5'b00010: n2486 = n2560;
      5'b00001: n2486 = n2560;
      default: n2486 = n2560;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2488 = 6'b100000;
      5'b01000: n2488 = n2477;
      5'b00100: n2488 = n2463;
      5'b00010: n2488 = n2463;
      5'b00001: n2488 = n2463;
      default: n2488 = n2463;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2489 = rd;
      5'b01000: n2489 = rd;
      5'b00100: n2489 = rd;
      5'b00010: n2489 = rd;
      5'b00001: n2489 = n2465;
      default: n2489 = rd;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n2490 = n2447[7:0]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2491 = n2490;
      5'b01000: n2491 = n2490;
      5'b00100: n2491 = n2471;
      5'b00010: n2491 = n2490;
      5'b00001: n2491 = n2490;
      default: n2491 = n2490;
    endcase
  /*# host_spi.vhdl:32:12 */
  assign n2492 = n2447[15:8]; // extract
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2493 = n2492;
      5'b01000: n2493 = n2492;
      5'b00100: n2493 = n2492;
      5'b00010: n2493 = n2468;
      5'b00001: n2493 = n2492;
      default: n2493 = n2492;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2495 = 1'b0;
      5'b01000: n2495 = n2480;
      5'b00100: n2495 = 1'b0;
      5'b00010: n2495 = 1'b0;
      5'b00001: n2495 = 1'b0;
      default: n2495 = 1'b0;
    endcase
  /*# host_spi.vhdl:73:17 */
  always @*
    case (n2485)
      5'b10000: n2497 = 1'b0;
      5'b01000: n2497 = 1'b0;
      5'b00100: n2497 = rd;
      5'b00010: n2497 = 1'b0;
      5'b00001: n2497 = 1'b0;
      default: n2497 = 1'b0;
    endcase
  /*# host_spi.vhdl:93:38 */
  assign n2498 = {25'b0, bits};  // uext
  /*# host_spi.vhdl:93:38 */
  assign n2500 = n2498 == 31'b0000000000000000000000000100000;
  /*# host_spi.vhdl:93:29 */
  assign n2501 = n2500 & rd;
  /*# host_spi.vhdl:96:36 */
  assign n2503 = addr + 16'b0000000000000001;
  /*# host_spi.vhdl:99:37 */
  assign n2504 = sh_out[14:0]; // extract
  /*# host_spi.vhdl:99:51 */
  assign n2506 = {n2504, 1'b0};
  /*# host_spi.vhdl:93:17 */
  assign n2507 = n2501 ? word : n2506;
  /*# host_spi.vhdl:92:13 */
  assign n2508 = n2513 ? n2503 : n2447;
  /*# host_spi.vhdl:93:17 */
  assign n2511 = n2501 ? 1'b1 : 1'b0;
  /*# host_spi.vhdl:92:13 */
  assign n2512 = n2455 ? n2507 : sh_out;
  /*# host_spi.vhdl:92:13 */
  assign n2513 = n2501 & n2455;
  /*# host_spi.vhdl:92:13 */
  assign n2515 = n2455 ? n2511 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n2516 = n2451 ? n2486 : n2560;
  /*# host_spi.vhdl:69:13 */
  assign n2517 = n2451 ? n2488 : bits;
  /*# host_spi.vhdl:69:13 */
  assign n2518 = n2451 ? n2461 : sh_in;
  /*# host_spi.vhdl:69:13 */
  assign n2519 = n2451 ? sh_out : n2512;
  /*# host_spi.vhdl:69:13 */
  assign n2520 = n2451 ? n2489 : rd;
  /*# host_spi.vhdl:69:13 */
  assign n2521 = {n2493, n2491};
  /*# host_spi.vhdl:69:13 */
  assign n2522 = n2451 ? n2521 : n2508;
  /*# host_spi.vhdl:69:13 */
  assign n2524 = n2451 ? n2495 : 1'b0;
  /*# host_spi.vhdl:69:13 */
  assign n2525 = n2451 ? n2497 : n2515;
  /*# host_spi.vhdl:65:13 */
  assign n2527 = n2458 ? n2560 : n2516;
  /*# host_spi.vhdl:65:13 */
  assign n2529 = n2458 ? 6'b000000 : n2517;
  /*# host_spi.vhdl:65:13 */
  assign n2530 = n2458 ? sh_in : n2518;
  /*# host_spi.vhdl:65:13 */
  assign n2532 = n2458 ? 16'b0000000000000000 : n2519;
  /*# host_spi.vhdl:65:13 */
  assign n2534 = n2458 ? 1'b0 : n2520;
  /*# host_spi.vhdl:65:13 */
  assign n2535 = n2458 ? n2447 : n2522;
  /*# host_spi.vhdl:65:13 */
  assign n2537 = n2458 ? 1'b0 : n2524;
  /*# host_spi.vhdl:65:13 */
  assign n2540 = n2458 ? 1'b0 : n2525;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2560 <= n2527;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2561 <= n2436;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2562 <= n2438;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2563 <= n2440;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2564 <= n2529;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2565 <= n2530;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2566 <= n2532;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2567 <= n2534;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2568 <= n2535;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2569 <= n2442;
  /*# host_spi.vhdl:46:9 */
  assign n2570 = n2443 ? bus_rdat : word;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2571 <= n2570;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2572 <= n2537;
  /*# host_spi.vhdl:46:9 */
  always @(posedge clk)
    n2573 <= n2540;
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
  wire [47:0] tb;
  wire [31:0] tb24;
  wire [7:0] irq;
  wire [383:0] cfg;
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
  wire n3;
  wire n4;
  wire n5;
  wire [7:0] n12;
  wire n14;
  wire n15;
  wire [5:0] n17;
  wire n18;
  wire n19;
  wire n20;
  wire n21;
  wire [1:0] n22;
  wire [30:0] n23;
  wire [31:0] n24;
  wire n26;
  wire n27;
  wire [5:0] n28;
  wire [5:0] n29;
  wire n30;
  wire [5:0] n31;
  wire n32;
  wire n33;
  wire n34;
  wire n35;
  wire [1:0] n36;
  wire [30:0] n37;
  wire [31:0] n38;
  wire n40;
  wire n41;
  wire [5:0] n42;
  wire [5:0] n43;
  wire n44;
  wire [5:0] n45;
  wire n46;
  wire n47;
  wire n48;
  wire n49;
  wire [1:0] n50;
  wire [30:0] n51;
  wire [31:0] n52;
  wire n54;
  wire n55;
  wire [5:0] n56;
  wire [5:0] n57;
  wire n58;
  wire [5:0] n59;
  wire n60;
  wire n61;
  wire n62;
  wire n63;
  wire [1:0] n64;
  wire [30:0] n65;
  wire [31:0] n66;
  wire n68;
  wire n69;
  wire [5:0] n70;
  wire [5:0] n71;
  wire n72;
  wire n73;
  wire [7:0] n74;
  wire [3:0] n78;
  localparam [31:0] n79 = 32'b00000000000000000000000000000000;
  wire [5:0] n81;
  wire [13:0] n83;
  wire [31:0] n84;
  wire [23:0] n87;
  wire [31:0] n89;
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
  wire [4:0] n91;
  wire [4:0] n92;
  wire [4:0] n93;
  wire [4:0] n94;
  wire [4:0] n95;
  wire [5:0] n96;
  wire [2:0] n97;
  wire [1:0] n98;
  wire n99;
  wire n100;
  wire n101;
  wire n102;
  wire [5:0] n103;
  wire [5:0] n104;
  wire [5:0] n105;
  wire [5:0] n106;
  wire [31:0] n107;
  wire n108;
  wire n109;
  wire [5:0] n110;
  wire [15:0] n112;
  wire n119;
  wire n121;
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
  wire [4:0] n127;
  wire [4:0] n128;
  wire [4:0] n129;
  wire [4:0] n130;
  wire [4:0] n131;
  wire [5:0] n132;
  wire [2:0] n133;
  wire [1:0] n134;
  wire n135;
  wire n136;
  wire n137;
  wire n138;
  wire [5:0] n139;
  wire [5:0] n140;
  wire [5:0] n141;
  wire [5:0] n142;
  wire [31:0] n143;
  wire n144;
  wire n145;
  wire [5:0] n146;
  wire [15:0] n148;
  wire n155;
  wire n157;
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
  wire [4:0] n163;
  wire [4:0] n164;
  wire [4:0] n165;
  wire [4:0] n166;
  wire [4:0] n167;
  wire [5:0] n168;
  wire [2:0] n169;
  wire [1:0] n170;
  wire n171;
  wire n172;
  wire n173;
  wire n174;
  wire [5:0] n175;
  wire [5:0] n176;
  wire [5:0] n177;
  wire [5:0] n178;
  wire [31:0] n179;
  wire n180;
  wire n181;
  wire [5:0] n182;
  wire [15:0] n184;
  wire n191;
  wire n193;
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
  wire [4:0] n199;
  wire [4:0] n200;
  wire [4:0] n201;
  wire [4:0] n202;
  wire [4:0] n203;
  wire [5:0] n204;
  wire [2:0] n205;
  wire [1:0] n206;
  wire n207;
  wire n208;
  wire n209;
  wire n210;
  wire [5:0] n211;
  wire [5:0] n212;
  wire [5:0] n213;
  wire [5:0] n214;
  wire [31:0] n215;
  wire n216;
  wire n217;
  wire [5:0] n218;
  wire [15:0] n220;
  wire n227;
  wire n229;
  wire [1:0] n234;
  wire [1:0] n237;
  wire [31:0] n240;
  wire [7:0] n248;
  wire n250;
  wire n251;
  wire n252;
  wire n253;
  wire [1:0] n254;
  wire [30:0] n255;
  wire [31:0] n256;
  wire n259;
  wire [31:0] n265;
  wire [31:0] n271;
  wire n273;
  wire [4:0] n274;
  wire [30:0] n275;
  wire n277;
  wire n278;
  wire [1:0] n279;
  localparam [3:0] n281 = 4'b0000;
  wire [3:0] n285;
  wire [4:0] n286;
  wire [30:0] n287;
  wire n289;
  wire n290;
  wire [1:0] n291;
  localparam [3:0] n293 = 4'b0000;
  wire [3:0] n297;
  wire [4:0] n298;
  wire [30:0] n299;
  wire n301;
  wire n302;
  wire [1:0] n303;
  wire n305;
  localparam [3:0] n306 = 4'b0000;
  wire [3:0] n309;
  wire [3:0] n311;
  wire [3:0] n314;
  wire [3:0] n317;
  wire n327;
  wire [47:0] n329;
  wire [31:0] n330;
  wire [31:0] n331;
  wire [31:0] n332;
  wire [31:0] n333;
  wire [31:0] n334;
  wire [31:0] n335;
  wire [31:0] n336;
  wire [31:0] n337;
  wire [31:0] n338;
  wire [31:0] n339;
  wire [31:0] n340;
  wire [31:0] n341;
  wire [31:0] n342;
  wire [31:0] n343;
  wire [7:0] n344;
  wire [7:0] n345;
  wire [31:0] n346;
  wire [31:0] n347;
  wire [31:0] n348;
  wire [31:0] n349;
  wire [31:0] n350;
  wire [31:0] n351;
  wire [31:0] n352;
  wire [31:0] n353;
  wire [31:0] n354;
  wire [31:0] n355;
  wire [31:0] n356;
  wire [31:0] n357;
  wire [31:0] n358;
  wire [31:0] n359;
  wire [7:0] n360;
  wire [7:0] n361;
  wire [31:0] n362;
  wire [31:0] n363;
  wire [31:0] n364;
  wire [31:0] n365;
  wire [31:0] n366;
  wire [31:0] n367;
  wire [31:0] n368;
  wire [31:0] n369;
  wire [31:0] n370;
  wire [31:0] n371;
  wire [31:0] n372;
  wire [31:0] n373;
  wire [31:0] n374;
  wire [31:0] n375;
  wire [7:0] n376;
  wire [7:0] n377;
  wire [31:0] n378;
  wire [31:0] n379;
  wire [31:0] n380;
  wire [31:0] n381;
  wire [31:0] n382;
  wire [31:0] n383;
  wire [31:0] n384;
  wire [31:0] n385;
  wire [31:0] n386;
  wire [31:0] n387;
  wire [31:0] n388;
  wire [31:0] n389;
  wire [31:0] n390;
  wire [31:0] n391;
  wire [7:0] n392;
  wire [7:0] n393;
  wire [7:0] n394;
  wire [7:0] n395;
  wire [7:0] n396;
  wire [7:0] n397;
  wire [7:0] n398;
  wire [7:0] n399;
  wire [7:0] n400;
  wire [7:0] n401;
  wire [7:0] n402;
  wire [7:0] n403;
  wire [7:0] n404;
  wire [7:0] n405;
  wire [30:0] n406;
  wire n408;
  wire n410;
  wire [1:0] n411;
  wire n413;
  wire n415;
  wire [1:0] n416;
  wire n418;
  wire n420;
  wire [1:0] n421;
  wire n423;
  wire [3:0] n424;
  wire n426;
  wire [7:0] n427;
  reg [15:0] n428;
  wire [15:0] n429;
  reg [15:0] n430;
  wire [1:0] n431;
  reg [1:0] n432;
  reg [3:0] n433;
  wire [15:0] n434;
  reg [15:0] n435;
  wire [1:0] n436;
  reg [1:0] n437;
  wire [15:0] n438;
  reg [15:0] n439;
  wire [1:0] n440;
  reg [1:0] n441;
  wire [7:0] n447;
  wire n449;
  wire n450;
  wire n451;
  wire n452;
  wire [1:0] n453;
  wire [30:0] n454;
  wire [31:0] n455;
  wire n458;
  wire [31:0] n464;
  wire [31:0] n470;
  wire n472;
  wire [4:0] n473;
  wire [30:0] n474;
  wire [1:0] n475;
  wire n477;
  wire [1:0] n479;
  wire [1:0] n481;
  wire [5:0] n483;
  wire n486;
  wire [1:0] n487;
  wire [1:0] n489;
  wire [4:0] n491;
  wire [1:0] n493;
  wire [1:0] n495;
  wire [4:0] n497;
  wire [1:0] n499;
  wire [1:0] n501;
  wire [5:0] n503;
  wire n506;
  wire [1:0] n507;
  wire [1:0] n509;
  wire [4:0] n511;
  wire [1:0] n513;
  wire [1:0] n515;
  wire [2:0] n517;
  wire [1:0] n519;
  wire [1:0] n521;
  wire [4:0] n523;
  wire [1:0] n525;
  wire [1:0] n527;
  wire [1:0] n529;
  wire n532;
  wire [1:0] n533;
  wire [1:0] n535;
  wire n537;
  wire [1:0] n539;
  wire [1:0] n541;
  wire n543;
  wire [1:0] n545;
  wire [1:0] n547;
  wire n549;
  wire [1:0] n551;
  wire [1:0] n553;
  wire n555;
  wire [1:0] n557;
  wire [1:0] n559;
  wire [4:0] n561;
  wire n564;
  wire [1:0] n565;
  wire [1:0] n567;
  wire [5:0] n569;
  wire [1:0] n571;
  wire [1:0] n573;
  wire [5:0] n575;
  wire n578;
  wire [1:0] n579;
  wire [1:0] n581;
  wire [5:0] n583;
  wire [1:0] n585;
  wire [1:0] n587;
  wire [5:0] n589;
  wire n592;
  wire [1:0] n593;
  wire [1:0] n595;
  wire n599;
  wire [1:0] n600;
  wire [1:0] n602;
  wire n606;
  wire [1:0] n607;
  wire [1:0] n609;
  wire n613;
  wire [8:0] n614;
  reg [383:0] n615;
  reg [3:0] n616;
  reg [23:0] n617;
  reg [63:0] n618;
  wire [383:0] n619;
  wire [3:0] n620;
  wire [23:0] n621;
  wire [63:0] n622;
  wire [15:0] n623;
  wire [17:0] n624;
  wire [17:0] n625;
  wire [17:0] n626;
  wire n627;
  wire [3:0] n628;
  wire n629;
  wire n630;
  wire [17:0] n631;
  wire [17:0] n632;
  wire [17:0] n633;
  wire [13:0] n634;
  wire [17:0] n635;
  wire [17:0] n636;
  wire [17:0] n637;
  wire [13:0] n638;
  wire [31:0] n640;
  wire [31:0] n641;
  wire n643;
  wire n651;
  wire [4:0] n654;
  wire n656;
  wire [4:0] n658;
  wire [4:0] n659;
  wire n660;
  wire [4:0] n662;
  wire [4:0] n663;
  wire n664;
  wire [4:0] n666;
  wire [4:0] n667;
  wire n668;
  wire [4:0] n670;
  wire [4:0] n671;
  wire n672;
  wire [4:0] n674;
  wire [4:0] n675;
  wire n676;
  wire [4:0] n678;
  wire [4:0] n679;
  wire n680;
  wire [4:0] n682;
  wire [4:0] n683;
  wire n684;
  wire [4:0] n686;
  wire [4:0] n687;
  wire n688;
  wire [4:0] n690;
  wire [4:0] n691;
  wire n692;
  wire [4:0] n694;
  wire [4:0] n695;
  wire n696;
  wire [4:0] n698;
  wire [4:0] n699;
  wire n700;
  wire [4:0] n702;
  wire [4:0] n703;
  wire n704;
  wire [4:0] n706;
  wire [4:0] n707;
  wire n708;
  wire [4:0] n710;
  wire [4:0] n711;
  wire n712;
  wire [4:0] n714;
  wire [4:0] n715;
  wire n716;
  wire [4:0] n718;
  wire [4:0] n719;
  wire n720;
  wire [4:0] n722;
  wire [4:0] n723;
  wire n724;
  wire [4:0] n726;
  wire [4:0] n727;
  wire n728;
  wire [4:0] n730;
  wire [4:0] n731;
  wire n732;
  wire [4:0] n734;
  wire [4:0] n735;
  wire n736;
  wire [4:0] n738;
  wire [4:0] n739;
  wire n740;
  wire [4:0] n742;
  wire [4:0] n743;
  wire n744;
  wire [4:0] n746;
  wire [4:0] n747;
  wire n755;
  wire [4:0] n758;
  wire n760;
  wire [4:0] n762;
  wire [4:0] n763;
  wire n764;
  wire [4:0] n766;
  wire [4:0] n767;
  wire n768;
  wire [4:0] n770;
  wire [4:0] n771;
  wire n772;
  wire [4:0] n774;
  wire [4:0] n775;
  wire n776;
  wire [4:0] n778;
  wire [4:0] n779;
  wire n780;
  wire [4:0] n782;
  wire [4:0] n783;
  wire n784;
  wire [4:0] n786;
  wire [4:0] n787;
  wire n788;
  wire [4:0] n790;
  wire [4:0] n791;
  wire n792;
  wire [4:0] n794;
  wire [4:0] n795;
  wire n796;
  wire [4:0] n798;
  wire [4:0] n799;
  wire n800;
  wire [4:0] n802;
  wire [4:0] n803;
  wire n804;
  wire [4:0] n806;
  wire [4:0] n807;
  wire n808;
  wire [4:0] n810;
  wire [4:0] n811;
  wire n812;
  wire [4:0] n814;
  wire [4:0] n815;
  wire n816;
  wire [4:0] n818;
  wire [4:0] n819;
  wire n820;
  wire [4:0] n822;
  wire [4:0] n823;
  wire n824;
  wire [4:0] n826;
  wire [4:0] n827;
  wire n828;
  wire [4:0] n830;
  wire [4:0] n831;
  wire n832;
  wire [4:0] n834;
  wire [4:0] n835;
  wire n836;
  wire [4:0] n838;
  wire [4:0] n839;
  wire n840;
  wire [4:0] n842;
  wire [4:0] n843;
  wire n844;
  wire [4:0] n846;
  wire [4:0] n847;
  wire n848;
  wire [4:0] n850;
  wire [4:0] n851;
  wire n859;
  wire [4:0] n862;
  wire n864;
  wire [4:0] n866;
  wire [4:0] n867;
  wire n868;
  wire [4:0] n870;
  wire [4:0] n871;
  wire n872;
  wire [4:0] n874;
  wire [4:0] n875;
  wire n876;
  wire [4:0] n878;
  wire [4:0] n879;
  wire n880;
  wire [4:0] n882;
  wire [4:0] n883;
  wire n884;
  wire [4:0] n886;
  wire [4:0] n887;
  wire n888;
  wire [4:0] n890;
  wire [4:0] n891;
  wire n892;
  wire [4:0] n894;
  wire [4:0] n895;
  wire n896;
  wire [4:0] n898;
  wire [4:0] n899;
  wire n900;
  wire [4:0] n902;
  wire [4:0] n903;
  wire n904;
  wire [4:0] n906;
  wire [4:0] n907;
  wire n908;
  wire [4:0] n910;
  wire [4:0] n911;
  wire n912;
  wire [4:0] n914;
  wire [4:0] n915;
  wire n916;
  wire [4:0] n918;
  wire [4:0] n919;
  wire n920;
  wire [4:0] n922;
  wire [4:0] n923;
  wire n924;
  wire [4:0] n926;
  wire [4:0] n927;
  wire n928;
  wire [4:0] n930;
  wire [4:0] n931;
  wire n932;
  wire [4:0] n934;
  wire [4:0] n935;
  wire n936;
  wire [4:0] n938;
  wire [4:0] n939;
  wire n940;
  wire [4:0] n942;
  wire [4:0] n943;
  wire n944;
  wire [4:0] n946;
  wire [4:0] n947;
  wire n948;
  wire [4:0] n950;
  wire [4:0] n951;
  wire n952;
  wire [4:0] n954;
  wire [4:0] n955;
  wire n963;
  wire [4:0] n966;
  wire n968;
  wire [4:0] n970;
  wire [4:0] n971;
  wire n972;
  wire [4:0] n974;
  wire [4:0] n975;
  wire n976;
  wire [4:0] n978;
  wire [4:0] n979;
  wire n980;
  wire [4:0] n982;
  wire [4:0] n983;
  wire n984;
  wire [4:0] n986;
  wire [4:0] n987;
  wire n988;
  wire [4:0] n990;
  wire [4:0] n991;
  wire n992;
  wire [4:0] n994;
  wire [4:0] n995;
  wire n996;
  wire [4:0] n998;
  wire [4:0] n999;
  wire n1000;
  wire [4:0] n1002;
  wire [4:0] n1003;
  wire n1004;
  wire [4:0] n1006;
  wire [4:0] n1007;
  wire n1008;
  wire [4:0] n1010;
  wire [4:0] n1011;
  wire n1012;
  wire [4:0] n1014;
  wire [4:0] n1015;
  wire n1016;
  wire [4:0] n1018;
  wire [4:0] n1019;
  wire n1020;
  wire [4:0] n1022;
  wire [4:0] n1023;
  wire n1024;
  wire [4:0] n1026;
  wire [4:0] n1027;
  wire n1028;
  wire [4:0] n1030;
  wire [4:0] n1031;
  wire n1032;
  wire [4:0] n1034;
  wire [4:0] n1035;
  wire n1036;
  wire [4:0] n1038;
  wire [4:0] n1039;
  wire n1040;
  wire [4:0] n1042;
  wire [4:0] n1043;
  wire n1044;
  wire [4:0] n1046;
  wire [4:0] n1047;
  wire n1048;
  wire [4:0] n1050;
  wire [4:0] n1051;
  wire n1052;
  wire [4:0] n1054;
  wire [4:0] n1055;
  wire n1056;
  wire [4:0] n1058;
  wire [4:0] n1059;
  wire n1067;
  wire [4:0] n1070;
  wire n1072;
  wire [4:0] n1074;
  wire [4:0] n1075;
  wire n1076;
  wire [4:0] n1078;
  wire [4:0] n1079;
  wire n1080;
  wire [4:0] n1082;
  wire [4:0] n1083;
  wire n1084;
  wire [4:0] n1086;
  wire [4:0] n1087;
  wire n1088;
  wire [4:0] n1090;
  wire [4:0] n1091;
  wire n1092;
  wire [4:0] n1094;
  wire [4:0] n1095;
  wire n1096;
  wire [4:0] n1098;
  wire [4:0] n1099;
  wire n1100;
  wire [4:0] n1102;
  wire [4:0] n1103;
  wire n1104;
  wire [4:0] n1106;
  wire [4:0] n1107;
  wire n1108;
  wire [4:0] n1110;
  wire [4:0] n1111;
  wire n1112;
  wire [4:0] n1114;
  wire [4:0] n1115;
  wire n1116;
  wire [4:0] n1118;
  wire [4:0] n1119;
  wire n1120;
  wire [4:0] n1122;
  wire [4:0] n1123;
  wire n1124;
  wire [4:0] n1126;
  wire [4:0] n1127;
  wire n1128;
  wire [4:0] n1130;
  wire [4:0] n1131;
  wire n1132;
  wire [4:0] n1134;
  wire [4:0] n1135;
  wire n1136;
  wire [4:0] n1138;
  wire [4:0] n1139;
  wire n1140;
  wire [4:0] n1142;
  wire [4:0] n1143;
  wire n1144;
  wire [4:0] n1146;
  wire [4:0] n1147;
  wire n1148;
  wire [4:0] n1150;
  wire [4:0] n1151;
  wire n1152;
  wire [4:0] n1154;
  wire [4:0] n1155;
  wire n1156;
  wire [4:0] n1158;
  wire [4:0] n1159;
  wire n1160;
  wire [4:0] n1162;
  wire [4:0] n1163;
  wire n1171;
  wire [4:0] n1174;
  wire n1176;
  wire [4:0] n1178;
  wire [4:0] n1179;
  wire n1180;
  wire [4:0] n1182;
  wire [4:0] n1183;
  wire n1184;
  wire [4:0] n1186;
  wire [4:0] n1187;
  wire n1188;
  wire [4:0] n1190;
  wire [4:0] n1191;
  wire n1192;
  wire [4:0] n1194;
  wire [4:0] n1195;
  wire n1196;
  wire [4:0] n1198;
  wire [4:0] n1199;
  wire n1200;
  wire [4:0] n1202;
  wire [4:0] n1203;
  wire n1204;
  wire [4:0] n1206;
  wire [4:0] n1207;
  wire n1208;
  wire [4:0] n1210;
  wire [4:0] n1211;
  wire n1212;
  wire [4:0] n1214;
  wire [4:0] n1215;
  wire n1216;
  wire [4:0] n1218;
  wire [4:0] n1219;
  wire n1220;
  wire [4:0] n1222;
  wire [4:0] n1223;
  wire n1224;
  wire [4:0] n1226;
  wire [4:0] n1227;
  wire n1228;
  wire [4:0] n1230;
  wire [4:0] n1231;
  wire n1232;
  wire [4:0] n1234;
  wire [4:0] n1235;
  wire n1236;
  wire [4:0] n1238;
  wire [4:0] n1239;
  wire n1240;
  wire [4:0] n1242;
  wire [4:0] n1243;
  wire n1244;
  wire [4:0] n1246;
  wire [4:0] n1247;
  wire n1248;
  wire [4:0] n1250;
  wire [4:0] n1251;
  wire n1252;
  wire [4:0] n1254;
  wire [4:0] n1255;
  wire n1256;
  wire [4:0] n1258;
  wire [4:0] n1259;
  wire n1260;
  wire [4:0] n1262;
  wire [4:0] n1263;
  wire n1264;
  wire [4:0] n1266;
  wire [4:0] n1267;
  wire n1275;
  wire [4:0] n1278;
  wire n1280;
  wire [4:0] n1282;
  wire [4:0] n1283;
  wire n1284;
  wire [4:0] n1286;
  wire [4:0] n1287;
  wire n1288;
  wire [4:0] n1290;
  wire [4:0] n1291;
  wire n1292;
  wire [4:0] n1294;
  wire [4:0] n1295;
  wire n1296;
  wire [4:0] n1298;
  wire [4:0] n1299;
  wire n1300;
  wire [4:0] n1302;
  wire [4:0] n1303;
  wire n1304;
  wire [4:0] n1306;
  wire [4:0] n1307;
  wire n1308;
  wire [4:0] n1310;
  wire [4:0] n1311;
  wire n1312;
  wire [4:0] n1314;
  wire [4:0] n1315;
  wire n1316;
  wire [4:0] n1318;
  wire [4:0] n1319;
  wire n1320;
  wire [4:0] n1322;
  wire [4:0] n1323;
  wire n1324;
  wire [4:0] n1326;
  wire [4:0] n1327;
  wire n1328;
  wire [4:0] n1330;
  wire [4:0] n1331;
  wire n1332;
  wire [4:0] n1334;
  wire [4:0] n1335;
  wire n1336;
  wire [4:0] n1338;
  wire [4:0] n1339;
  wire n1340;
  wire [4:0] n1342;
  wire [4:0] n1343;
  wire n1344;
  wire [4:0] n1346;
  wire [4:0] n1347;
  wire n1348;
  wire [4:0] n1350;
  wire [4:0] n1351;
  wire n1352;
  wire [4:0] n1354;
  wire [4:0] n1355;
  wire n1356;
  wire [4:0] n1358;
  wire [4:0] n1359;
  wire n1360;
  wire [4:0] n1362;
  wire [4:0] n1363;
  wire n1364;
  wire [4:0] n1366;
  wire [4:0] n1367;
  wire n1368;
  wire [4:0] n1370;
  wire [4:0] n1371;
  wire n1379;
  wire [4:0] n1382;
  wire n1384;
  wire [4:0] n1386;
  wire [4:0] n1387;
  wire n1388;
  wire [4:0] n1390;
  wire [4:0] n1391;
  wire n1392;
  wire [4:0] n1394;
  wire [4:0] n1395;
  wire n1396;
  wire [4:0] n1398;
  wire [4:0] n1399;
  wire n1400;
  wire [4:0] n1402;
  wire [4:0] n1403;
  wire n1404;
  wire [4:0] n1406;
  wire [4:0] n1407;
  wire n1408;
  wire [4:0] n1410;
  wire [4:0] n1411;
  wire n1412;
  wire [4:0] n1414;
  wire [4:0] n1415;
  wire n1416;
  wire [4:0] n1418;
  wire [4:0] n1419;
  wire n1420;
  wire [4:0] n1422;
  wire [4:0] n1423;
  wire n1424;
  wire [4:0] n1426;
  wire [4:0] n1427;
  wire n1428;
  wire [4:0] n1430;
  wire [4:0] n1431;
  wire n1432;
  wire [4:0] n1434;
  wire [4:0] n1435;
  wire n1436;
  wire [4:0] n1438;
  wire [4:0] n1439;
  wire n1440;
  wire [4:0] n1442;
  wire [4:0] n1443;
  wire n1444;
  wire [4:0] n1446;
  wire [4:0] n1447;
  wire n1448;
  wire [4:0] n1450;
  wire [4:0] n1451;
  wire n1452;
  wire [4:0] n1454;
  wire [4:0] n1455;
  wire n1456;
  wire [4:0] n1458;
  wire [4:0] n1459;
  wire n1460;
  wire [4:0] n1462;
  wire [4:0] n1463;
  wire n1464;
  wire [4:0] n1466;
  wire [4:0] n1467;
  wire n1468;
  wire [4:0] n1470;
  wire [4:0] n1471;
  wire n1472;
  wire [4:0] n1474;
  wire [4:0] n1475;
  wire n1477;
  wire n1480;
  wire [39:0] n1481;
  wire [39:0] n1482;
  wire n1484;
  wire n1486;
  wire [39:0] n1488;
  wire [4:0] n1489;
  wire [15:0] n1490;
  wire [4:0] n1491;
  wire [15:0] n1492;
  wire [15:0] n1493;
  wire [4:0] n1494;
  wire [15:0] n1495;
  wire [15:0] n1496;
  wire [4:0] n1497;
  wire [15:0] n1498;
  wire [15:0] n1499;
  wire [4:0] n1500;
  wire [15:0] n1501;
  wire [15:0] n1502;
  wire [4:0] n1503;
  wire [15:0] n1504;
  wire [15:0] n1505;
  wire [4:0] n1506;
  wire [15:0] n1507;
  wire [15:0] n1508;
  wire [4:0] n1509;
  wire [15:0] n1510;
  wire [15:0] n1511;
  wire [15:0] n1513;
  wire [15:0] n1514;
  wire [15:0] n1515;
  wire [1:0] n1516;
  wire [1:0] n1519;
  wire [15:0] n1523;
  wire [30:0] n1525;
  wire n1527;
  wire n1529;
  wire n1531;
  wire n1533;
  wire [15:0] n1534;
  wire n1536;
  wire [1:0] n1537;
  wire [15:0] n1539;
  wire n1541;
  wire [15:0] n1542;
  wire n1544;
  wire [1:0] n1545;
  wire [15:0] n1547;
  wire n1549;
  wire [15:0] n1551;
  wire n1553;
  wire [8:0] n1554;
  reg [15:0] n1556;
  wire [7:0] n1562;
  wire n1564;
  wire n1565;
  wire n1566;
  wire n1567;
  wire [1:0] n1568;
  wire [30:0] n1569;
  wire [31:0] n1570;
  wire n1573;
  wire [31:0] n1579;
  wire [31:0] n1585;
  wire n1587;
  wire [4:0] n1588;
  wire [30:0] n1589;
  wire [1:0] n1590;
  wire [1:0] n1592;
  wire [14:0] n1596;
  wire [1:0] n1597;
  wire [15:0] n1600;
  wire n1602;
  wire [1:0] n1603;
  wire [1:0] n1605;
  wire [1:0] n1608;
  wire [1:0] n1610;
  wire [1:0] n1612;
  wire [1:0] n1614;
  wire n1619;
  wire [1:0] n1620;
  wire [1:0] n1622;
  wire n1626;
  wire [1:0] n1627;
  wire [1:0] n1629;
  wire [6:0] n1633;
  wire [1:0] n1634;
  wire [7:0] n1637;
  wire [8:0] n1639;
  wire [1:0] n1640;
  wire [1:0] n1642;
  wire [11:0] n1645;
  wire [12:0] n1647;
  wire [1:0] n1648;
  wire [1:0] n1650;
  wire [15:0] n1653;
  wire n1655;
  wire [3:0] n1656;
  reg [15:0] n1657;
  reg [63:0] n1658;
  wire [15:0] n1659;
  wire [63:0] n1660;
  wire [15:0] n1661;
  wire n1662;
  wire [15:0] n1664;
  wire [15:0] n1666;
  wire [31:0] n1668;
  wire [31:0] n1670;
  wire [17:0] n1672;
  wire [13:0] n1674;
  wire [13:0] n1675;
  wire [31:0] n1677;
  wire [31:0] n1679;
  wire [31:0] n1681;
  wire [47:0] n1683;
  wire [7:0] n1685;
  wire [383:0] n1687;
  wire [3:0] n1689;
  wire [23:0] n1690;
  wire [63:0] n1691;
  wire [63:0] n1692;
  wire [15:0] n1694;
  wire [15:0] n1696;
  wire n1698;
  wire n1700;
  wire [39:0] n1701;
  wire [31:0] n1713;
  wire n1736;
  wire [2:0] n1740;
  wire [30:0] n1741;
  wire n1743;
  wire n1746;
  wire [2:0] n1748;
  wire [30:0] n1749;
  wire n1751;
  wire n1753;
  wire [2:0] n1754;
  wire [30:0] n1755;
  wire n1757;
  wire n1759;
  wire [2:0] n1760;
  wire [30:0] n1761;
  wire n1763;
  wire n1765;
  wire [5:0] n1768;
  wire n1770;
  wire n1771;
  wire n1772;
  wire n1773;
  wire n1774;
  wire n1775;
  wire n1776;
  wire n1777;
  wire n1778;
  wire n1779;
  wire n1781;
  wire n1782;
  wire n1783;
  wire n1784;
  wire n1785;
  wire n1786;
  wire n1787;
  wire n1788;
  wire n1789;
  wire n1790;
  wire n1792;
  wire n1793;
  wire n1794;
  wire n1795;
  wire n1796;
  wire n1797;
  wire n1798;
  wire n1799;
  wire n1800;
  wire n1801;
  wire n1803;
  wire n1804;
  wire n1805;
  wire n1806;
  wire n1807;
  wire n1808;
  wire n1809;
  wire n1810;
  wire n1811;
  wire n1812;
  wire n1814;
  wire n1815;
  wire n1816;
  wire n1817;
  wire n1818;
  wire n1819;
  wire n1820;
  wire n1821;
  wire n1822;
  wire n1823;
  wire n1825;
  wire n1826;
  wire n1827;
  wire n1828;
  wire n1829;
  wire n1830;
  wire n1831;
  wire n1832;
  wire n1833;
  wire n1834;
  wire n1836;
  wire n1837;
  wire n1838;
  wire n1839;
  wire n1840;
  wire n1841;
  wire n1842;
  wire n1843;
  wire n1844;
  wire n1845;
  wire n1847;
  wire n1848;
  wire n1849;
  wire n1850;
  wire n1851;
  wire n1852;
  wire n1853;
  wire n1854;
  wire n1855;
  wire n1856;
  wire [23:0] n1857;
  wire [23:0] n1858;
  wire [3:0] n1859;
  wire [127:0] n1860;
  wire [127:0] n1861;
  wire [127:0] n1862;
  wire [127:0] n1863;
  wire [31:0] n1864;
  wire [31:0] n1865;
  wire [127:0] n1866;
  wire [11:0] n1867;
  wire [11:0] n1868;
  wire [23:0] n1869;
  wire [3:0] n1870;
  wire [7:0] n1871;
  wire [7:0] n1872;
  wire [7:0] n1873;
  reg [15:0] n1874;
  reg [15:0] n1875;
  reg [31:0] n1876;
  reg [31:0] n1877;
  reg [31:0] n1878;
  reg [31:0] n1879;
  reg [31:0] n1880;
  reg [31:0] n1881;
  reg [47:0] n1882;
  reg [7:0] n1883;
  reg [383:0] n1884;
  reg [3:0] n1885;
  reg [23:0] n1886;
  reg [63:0] n1887;
  reg [63:0] n1888;
  reg [15:0] n1889;
  reg [15:0] n1890;
  reg n1891;
  reg n1892;
  reg [39:0] n1893;
  wire [15:0] n1894;
  wire n1895;
  wire n1896;
  wire n1897;
  wire n1898;
  wire n1899;
  wire n1900;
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
  wire [3:0] n1911;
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
  wire n1922;
  wire n1923;
  wire n1924;
  wire n1925;
  wire n1926;
  wire n1927;
  wire [3:0] n1928;
  wire n1929;
  wire n1930;
  wire n1931;
  wire n1932;
  wire n1933;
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
  wire n1944;
  wire [3:0] n1945;
  wire n1946;
  wire n1947;
  wire n1948;
  wire n1949;
  wire n1950;
  wire n1951;
  wire n1952;
  wire n1953;
  wire n1954;
  wire n1955;
  wire n1956;
  wire n1957;
  wire n1958;
  wire n1959;
  wire n1960;
  wire n1961;
  wire [3:0] n1962;
  wire n1963;
  wire n1964;
  wire n1965;
  wire n1966;
  wire n1967;
  wire n1968;
  wire n1969;
  wire n1970;
  wire [5:0] n1971;
  wire [5:0] n1972;
  wire [5:0] n1973;
  wire [5:0] n1974;
  wire [5:0] n1975;
  wire [5:0] n1976;
  wire [5:0] n1977;
  wire [5:0] n1978;
  wire [23:0] n1979;
  wire n1980;
  wire n1981;
  wire n1982;
  wire n1983;
  wire n1984;
  wire n1985;
  wire n1986;
  wire n1987;
  wire [4:0] n1988;
  wire [4:0] n1989;
  wire [90:0] n1990;
  wire [4:0] n1991;
  wire [4:0] n1992;
  wire [90:0] n1993;
  wire [4:0] n1994;
  wire [4:0] n1995;
  wire [90:0] n1996;
  wire [4:0] n1997;
  wire [4:0] n1998;
  wire [90:0] n1999;
  wire [383:0] n2000;
  wire n2001;
  wire n2002;
  wire n2003;
  wire n2004;
  wire n2005;
  wire n2006;
  wire n2007;
  wire n2008;
  wire [4:0] n2009;
  wire [4:0] n2010;
  wire [4:0] n2011;
  wire [90:0] n2012;
  wire [4:0] n2013;
  wire [4:0] n2014;
  wire [90:0] n2015;
  wire [4:0] n2016;
  wire [4:0] n2017;
  wire [90:0] n2018;
  wire [4:0] n2019;
  wire [4:0] n2020;
  wire [85:0] n2021;
  wire [383:0] n2022;
  wire n2023;
  wire n2024;
  wire n2025;
  wire n2026;
  wire n2027;
  wire n2028;
  wire n2029;
  wire n2030;
  wire [24:0] n2031;
  wire [5:0] n2032;
  wire [5:0] n2033;
  wire [89:0] n2034;
  wire [5:0] n2035;
  wire [5:0] n2036;
  wire [89:0] n2037;
  wire [5:0] n2038;
  wire [5:0] n2039;
  wire [89:0] n2040;
  wire [5:0] n2041;
  wire [5:0] n2042;
  wire [64:0] n2043;
  wire [383:0] n2044;
  wire n2045;
  wire n2046;
  wire n2047;
  wire n2048;
  wire n2049;
  wire n2050;
  wire n2051;
  wire n2052;
  wire [9:0] n2053;
  wire [4:0] n2054;
  wire [4:0] n2055;
  wire [90:0] n2056;
  wire [4:0] n2057;
  wire [4:0] n2058;
  wire [90:0] n2059;
  wire [4:0] n2060;
  wire [4:0] n2061;
  wire [90:0] n2062;
  wire [4:0] n2063;
  wire [4:0] n2064;
  wire [80:0] n2065;
  wire [383:0] n2066;
  wire n2067;
  wire n2068;
  wire n2069;
  wire n2070;
  wire n2071;
  wire n2072;
  wire n2073;
  wire n2074;
  wire [30:0] n2075;
  wire [2:0] n2076;
  wire [2:0] n2077;
  wire [92:0] n2078;
  wire [2:0] n2079;
  wire [2:0] n2080;
  wire [92:0] n2081;
  wire [2:0] n2082;
  wire [2:0] n2083;
  wire [92:0] n2084;
  wire [2:0] n2085;
  wire [2:0] n2086;
  wire [61:0] n2087;
  wire [383:0] n2088;
  wire n2089;
  wire n2090;
  wire n2091;
  wire n2092;
  wire n2093;
  wire n2094;
  wire n2095;
  wire n2096;
  wire [14:0] n2097;
  wire [4:0] n2098;
  wire [4:0] n2099;
  wire [90:0] n2100;
  wire [4:0] n2101;
  wire [4:0] n2102;
  wire [90:0] n2103;
  wire [4:0] n2104;
  wire [4:0] n2105;
  wire [90:0] n2106;
  wire [4:0] n2107;
  wire [4:0] n2108;
  wire [75:0] n2109;
  wire [383:0] n2110;
  wire n2111;
  wire n2112;
  wire n2113;
  wire n2114;
  wire n2115;
  wire n2116;
  wire n2117;
  wire n2118;
  wire [33:0] n2119;
  wire [1:0] n2120;
  wire [1:0] n2121;
  wire [93:0] n2122;
  wire [1:0] n2123;
  wire [1:0] n2124;
  wire [93:0] n2125;
  wire [1:0] n2126;
  wire [1:0] n2127;
  wire [93:0] n2128;
  wire [1:0] n2129;
  wire [1:0] n2130;
  wire [59:0] n2131;
  wire [383:0] n2132;
  wire n2133;
  wire n2134;
  wire n2135;
  wire n2136;
  wire n2137;
  wire n2138;
  wire n2139;
  wire n2140;
  wire [35:0] n2141;
  wire n2142;
  wire n2143;
  wire [94:0] n2144;
  wire n2145;
  wire n2146;
  wire [94:0] n2147;
  wire n2148;
  wire n2149;
  wire [94:0] n2150;
  wire n2151;
  wire n2152;
  wire [58:0] n2153;
  wire [383:0] n2154;
  wire n2155;
  wire n2156;
  wire n2157;
  wire n2158;
  wire n2159;
  wire n2160;
  wire n2161;
  wire n2162;
  wire [36:0] n2163;
  wire n2164;
  wire n2165;
  wire [94:0] n2166;
  wire n2167;
  wire n2168;
  wire [94:0] n2169;
  wire n2170;
  wire n2171;
  wire [94:0] n2172;
  wire n2173;
  wire n2174;
  wire [57:0] n2175;
  wire [383:0] n2176;
  wire n2177;
  wire n2178;
  wire n2179;
  wire n2180;
  wire n2181;
  wire n2182;
  wire n2183;
  wire n2184;
  wire [37:0] n2185;
  wire n2186;
  wire n2187;
  wire [94:0] n2188;
  wire n2189;
  wire n2190;
  wire [94:0] n2191;
  wire n2192;
  wire n2193;
  wire [94:0] n2194;
  wire n2195;
  wire n2196;
  wire [56:0] n2197;
  wire [383:0] n2198;
  wire n2199;
  wire n2200;
  wire n2201;
  wire n2202;
  wire n2203;
  wire n2204;
  wire n2205;
  wire n2206;
  wire [38:0] n2207;
  wire n2208;
  wire n2209;
  wire [94:0] n2210;
  wire n2211;
  wire n2212;
  wire [94:0] n2213;
  wire n2214;
  wire n2215;
  wire [94:0] n2216;
  wire n2217;
  wire n2218;
  wire [55:0] n2219;
  wire [383:0] n2220;
  wire n2221;
  wire n2222;
  wire n2223;
  wire n2224;
  wire n2225;
  wire n2226;
  wire n2227;
  wire n2228;
  wire [19:0] n2229;
  wire [4:0] n2230;
  wire [4:0] n2231;
  wire [90:0] n2232;
  wire [4:0] n2233;
  wire [4:0] n2234;
  wire [90:0] n2235;
  wire [4:0] n2236;
  wire [4:0] n2237;
  wire [90:0] n2238;
  wire [4:0] n2239;
  wire [4:0] n2240;
  wire [70:0] n2241;
  wire [383:0] n2242;
  wire n2243;
  wire n2244;
  wire n2245;
  wire n2246;
  wire n2247;
  wire n2248;
  wire n2249;
  wire n2250;
  wire [45:0] n2251;
  wire [5:0] n2252;
  wire [5:0] n2253;
  wire [89:0] n2254;
  wire [5:0] n2255;
  wire [5:0] n2256;
  wire [89:0] n2257;
  wire [5:0] n2258;
  wire [5:0] n2259;
  wire [89:0] n2260;
  wire [5:0] n2261;
  wire [5:0] n2262;
  wire [43:0] n2263;
  wire [383:0] n2264;
  wire n2265;
  wire n2266;
  wire n2267;
  wire n2268;
  wire n2269;
  wire n2270;
  wire n2271;
  wire n2272;
  wire [39:0] n2273;
  wire [5:0] n2274;
  wire [5:0] n2275;
  wire [89:0] n2276;
  wire [5:0] n2277;
  wire [5:0] n2278;
  wire [89:0] n2279;
  wire [5:0] n2280;
  wire [5:0] n2281;
  wire [89:0] n2282;
  wire [5:0] n2283;
  wire [5:0] n2284;
  wire [49:0] n2285;
  wire [383:0] n2286;
  wire n2287;
  wire n2288;
  wire n2289;
  wire n2290;
  wire n2291;
  wire n2292;
  wire n2293;
  wire n2294;
  wire [51:0] n2295;
  wire [5:0] n2296;
  wire [5:0] n2297;
  wire [89:0] n2298;
  wire [5:0] n2299;
  wire [5:0] n2300;
  wire [89:0] n2301;
  wire [5:0] n2302;
  wire [5:0] n2303;
  wire [89:0] n2304;
  wire [5:0] n2305;
  wire [5:0] n2306;
  wire [37:0] n2307;
  wire [383:0] n2308;
  wire n2309;
  wire n2310;
  wire n2311;
  wire n2312;
  wire n2313;
  wire n2314;
  wire n2315;
  wire n2316;
  wire [57:0] n2317;
  wire [5:0] n2318;
  wire [5:0] n2319;
  wire [89:0] n2320;
  wire [5:0] n2321;
  wire [5:0] n2322;
  wire [89:0] n2323;
  wire [5:0] n2324;
  wire [5:0] n2325;
  wire [89:0] n2326;
  wire [5:0] n2327;
  wire [5:0] n2328;
  wire [31:0] n2329;
  wire [383:0] n2330;
  wire n2331;
  wire n2332;
  wire n2333;
  wire n2334;
  wire n2335;
  wire n2336;
  wire n2337;
  wire n2338;
  wire [63:0] n2339;
  wire [15:0] n2340;
  wire [15:0] n2341;
  wire [79:0] n2342;
  wire [15:0] n2343;
  wire [15:0] n2344;
  wire [79:0] n2345;
  wire [15:0] n2346;
  wire [15:0] n2347;
  wire [79:0] n2348;
  wire [15:0] n2349;
  wire [15:0] n2350;
  wire [15:0] n2351;
  wire [383:0] n2352;
  wire n2353;
  wire n2354;
  wire n2355;
  wire n2356;
  wire n2357;
  wire n2358;
  wire n2359;
  wire n2360;
  wire [79:0] n2361;
  wire [15:0] n2362;
  wire [15:0] n2363;
  wire [79:0] n2364;
  wire [15:0] n2365;
  wire [15:0] n2366;
  wire [79:0] n2367;
  wire [15:0] n2368;
  wire [15:0] n2369;
  wire [79:0] n2370;
  wire [15:0] n2371;
  wire [15:0] n2372;
  wire [383:0] n2373;
  wire n2374;
  wire n2375;
  wire n2376;
  wire n2377;
  wire n2378;
  wire n2379;
  wire n2380;
  wire n2381;
  wire [15:0] n2382;
  wire [15:0] n2383;
  wire [15:0] n2384;
  wire [15:0] n2385;
  wire [15:0] n2386;
  wire [15:0] n2387;
  wire [15:0] n2388;
  wire [15:0] n2389;
  wire [63:0] n2390;
  wire [15:0] n2391;
  wire [5:0] n2392;
  wire n2393;
  wire [31:0] n2394;
  wire [15:0] n2395;
  wire [111:0] n2396;
  wire [127:0] n2398;
  wire [31:0] n2399;
  wire [15:0] n2400;
  wire n2401;
  wire n2402;
  wire n2403;
  wire n2404;
  wire n2405;
  wire n2406;
  wire n2407;
  wire n2408;
  wire [15:0] n2409;
  wire [15:0] n2410;
  wire [15:0] n2411;
  wire [15:0] n2412;
  wire [15:0] n2413;
  wire [15:0] n2414;
  wire [15:0] n2415;
  wire [15:0] n2416;
  wire [63:0] n2417;
  wire [15:0] n2418;
  wire [5:0] n2419;
  wire n2420;
  wire [2:0] n2421;
  wire [2:0] n2422;
  assign uo_out = n1871; //(module output)
  assign uio_out = n1872; //(module output)
  assign uio_oe = n1873; //(module output)
  /*# pemu_top.vhdl:54:18 */
  assign rdat = reg_dat; // (signal)
  /*# pemu_top.vhdl:57:12 */
  assign reg_dat = n1874; // (signal)
  /*# pemu_top.vhdl:58:12 */
  assign scratch = n1875; // (signal)
  /*# pemu_top.vhdl:60:12 */
  assign prog_sel = n15; // (signal)
  /*# pemu_top.vhdl:61:12 */
  assign pc_arr = n1857; // (signal)
  /*# pemu_top.vhdl:63:12 */
  assign prog_raddr = n1858; // (signal)
  /*# pemu_top.vhdl:64:12 */
  assign pair_v = n1859; // (signal)
  /*# pemu_top.vhdl:66:12 */
  assign pin_out = n1876; // (signal)
  /*# pemu_top.vhdl:66:21 */
  assign pin_dir = n1877; // (signal)
  /*# pemu_top.vhdl:66:30 */
  assign pin_od = n1878; // (signal)
  /*# pemu_top.vhdl:67:12 */
  assign pad = n84; // (signal)
  /*# pemu_top.vhdl:67:17 */
  assign s1 = n1879; // (signal)
  /*# pemu_top.vhdl:67:21 */
  assign s2 = n1880; // (signal)
  /*# pemu_top.vhdl:67:25 */
  assign s3 = n1881; // (signal)
  /*# pemu_top.vhdl:68:12 */
  assign tb = n1882; // (signal)
  /*# pemu_top.vhdl:69:12 */
  assign tb24 = n89; // (signal)
  /*# pemu_top.vhdl:70:12 */
  assign irq = n1883; // (signal)
  /*# pemu_top.vhdl:72:12 */
  assign cfg = n1884; // (signal)
  /*# pemu_top.vhdl:73:12 */
  assign enable = n1885; // (signal)
  /*# pemu_top.vhdl:73:20 */
  assign restart = n311; // (signal)
  /*# pemu_top.vhdl:75:12 */
  assign start_pc = n1886; // (signal)
  /*# pemu_top.vhdl:76:12 */
  assign om = n1860; // (signal)
  /*# pemu_top.vhdl:76:16 */
  assign ov = n1861; // (signal)
  /*# pemu_top.vhdl:76:20 */
  assign dm = n1862; // (signal)
  /*# pemu_top.vhdl:76:24 */
  assign dv = n1863; // (signal)
  /*# pemu_top.vhdl:78:12 */
  assign iset = n1864; // (signal)
  /*# pemu_top.vhdl:78:18 */
  assign iclr = n1865; // (signal)
  /*# pemu_top.vhdl:79:12 */
  assign tx_push = n314; // (signal)
  /*# pemu_top.vhdl:79:21 */
  assign rx_pop = n317; // (signal)
  /*# pemu_top.vhdl:80:12 */
  assign tx_lo = n1887; // (signal)
  /*# pemu_top.vhdl:81:12 */
  assign tx_word = n240; // (signal)
  /*# pemu_top.vhdl:82:12 */
  assign rx_data = n1866; // (signal)
  /*# pemu_top.vhdl:84:12 */
  assign tx_lvl = n1867; // (signal)
  /*# pemu_top.vhdl:84:20 */
  assign rx_lvl = n1868; // (signal)
  /*# pemu_top.vhdl:85:12 */
  assign pc_dbg = n1869; // (signal)
  /*# pemu_top.vhdl:86:12 */
  assign f_dbg = n1870; // (signal)
  /*# pemu_top.vhdl:87:12 */
  assign rx_hold = n1888; // (signal)
  /*# pemu_top.vhdl:90:12 */
  assign code = n1889; // (signal)
  /*# pemu_top.vhdl:90:18 */
  assign hits = n1890; // (signal)
  /*# pemu_top.vhdl:91:12 */
  assign armed = n1891; // (signal)
  /*# pemu_top.vhdl:91:19 */
  assign ev = n1892; // (signal)
  /*# pemu_top.vhdl:93:12 */
  assign grp = n1893; // (signal)
  /*# pemu_top.vhdl:115:5 */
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
  /*# pemu_top.vhdl:118:25 */
  assign n3 = ui_in[0]; // extract
  /*# pemu_top.vhdl:118:43 */
  assign n4 = ui_in[1]; // extract
  /*# pemu_top.vhdl:118:61 */
  assign n5 = ui_in[2]; // extract
  /*# pemu_top.vhdl:123:30 */
  assign n12 = addr[15:8]; // extract
  /*# pemu_top.vhdl:123:44 */
  assign n14 = n12 == 8'b00000000;
  /*# pemu_top.vhdl:123:21 */
  assign n15 = n14 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:127:30 */
  assign n17 = addr[5:0]; // extract
  /*# pemu_top.vhdl:127:63 */
  assign n18 = enable[0]; // extract
  /*# pemu_top.vhdl:127:67 */
  assign n19 = ~n18;
  /*# pemu_top.vhdl:127:73 */
  assign n20 = re & n19;
  /*# pemu_top.vhdl:128:26 */
  assign n21 = prog_sel & n20;
  /*# pemu_top.vhdl:128:64 */
  assign n22 = addr[7:6]; // extract
  /*# pemu_top.vhdl:128:49 */
  assign n23 = {29'b0, n22};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n24 = {1'b0, n23};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n26 = n24 == 32'b00000000000000000000000000000000;
  /*# pemu_top.vhdl:128:45 */
  assign n27 = n26 & n21;
  /*# pemu_top.vhdl:127:52 */
  assign n28 = n27 ? n17 : n29;
  /*# pemu_top.vhdl:129:37 */
  assign n29 = pc_arr[23:18]; // extract
  /*# pemu_top.vhdl:130:29 */
  assign n30 = cfg[327]; // extract
  /*# pemu_top.vhdl:127:30 */
  assign n31 = addr[5:0]; // extract
  /*# pemu_top.vhdl:127:63 */
  assign n32 = enable[1]; // extract
  /*# pemu_top.vhdl:127:67 */
  assign n33 = ~n32;
  /*# pemu_top.vhdl:127:73 */
  assign n34 = re & n33;
  /*# pemu_top.vhdl:128:26 */
  assign n35 = prog_sel & n34;
  /*# pemu_top.vhdl:128:64 */
  assign n36 = addr[7:6]; // extract
  /*# pemu_top.vhdl:128:49 */
  assign n37 = {29'b0, n36};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n38 = {1'b0, n37};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n40 = n38 == 32'b00000000000000000000000000000001;
  /*# pemu_top.vhdl:128:45 */
  assign n41 = n40 & n35;
  /*# pemu_top.vhdl:127:52 */
  assign n42 = n41 ? n31 : n43;
  /*# pemu_top.vhdl:129:37 */
  assign n43 = pc_arr[17:12]; // extract
  /*# pemu_top.vhdl:130:29 */
  assign n44 = cfg[231]; // extract
  /*# pemu_top.vhdl:127:30 */
  assign n45 = addr[5:0]; // extract
  /*# pemu_top.vhdl:127:63 */
  assign n46 = enable[2]; // extract
  /*# pemu_top.vhdl:127:67 */
  assign n47 = ~n46;
  /*# pemu_top.vhdl:127:73 */
  assign n48 = re & n47;
  /*# pemu_top.vhdl:128:26 */
  assign n49 = prog_sel & n48;
  /*# pemu_top.vhdl:128:64 */
  assign n50 = addr[7:6]; // extract
  /*# pemu_top.vhdl:128:49 */
  assign n51 = {29'b0, n50};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n52 = {1'b0, n51};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n54 = n52 == 32'b00000000000000000000000000000010;
  /*# pemu_top.vhdl:128:45 */
  assign n55 = n54 & n49;
  /*# pemu_top.vhdl:127:52 */
  assign n56 = n55 ? n45 : n57;
  /*# pemu_top.vhdl:129:37 */
  assign n57 = pc_arr[11:6]; // extract
  /*# pemu_top.vhdl:130:29 */
  assign n58 = cfg[135]; // extract
  /*# pemu_top.vhdl:127:30 */
  assign n59 = addr[5:0]; // extract
  /*# pemu_top.vhdl:127:63 */
  assign n60 = enable[3]; // extract
  /*# pemu_top.vhdl:127:67 */
  assign n61 = ~n60;
  /*# pemu_top.vhdl:127:73 */
  assign n62 = re & n61;
  /*# pemu_top.vhdl:128:26 */
  assign n63 = prog_sel & n62;
  /*# pemu_top.vhdl:128:64 */
  assign n64 = addr[7:6]; // extract
  /*# pemu_top.vhdl:128:49 */
  assign n65 = {29'b0, n64};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n66 = {1'b0, n65};  // uext
  /*# pemu_top.vhdl:128:78 */
  assign n68 = n66 == 32'b00000000000000000000000000000011;
  /*# pemu_top.vhdl:128:45 */
  assign n69 = n68 & n63;
  /*# pemu_top.vhdl:127:52 */
  assign n70 = n69 ? n59 : n71;
  /*# pemu_top.vhdl:129:37 */
  assign n71 = pc_arr[5:0]; // extract
  /*# pemu_top.vhdl:130:29 */
  assign n72 = cfg[39]; // extract
  /*# pemu_top.vhdl:133:5 */
  prog_mem_Brtl u_prog (
    .clk(clk),
    .we(n73),
    .waddr(n74),
    .wdata(wdat),
    .pair(pair_v),
    .raddr(prog_raddr),
    .rdata(instr_arr));
  /*# pemu_top.vhdl:135:34 */
  assign n73 = we & prog_sel;
  /*# pemu_top.vhdl:135:61 */
  assign n74 = addr[7:0]; // extract
  /*# pemu_top.vhdl:144:42 */
  assign n78 = ui_in[7:4]; // extract
  /*# pemu_top.vhdl:145:35 */
  assign n81 = pin_out[9:4]; // extract
  /*# pemu_top.vhdl:141:18 */
  assign n83 = n79[31:18]; // extract
  /*# pemu_top.vhdl:141:18 */
  assign n84 = {n83, uio_in, n81, n78};
  /*# pemu_top.vhdl:150:15 */
  assign n87 = tb[23:0]; // extract
  /*# pemu_top.vhdl:150:29 */
  assign n89 = {n87, 8'b00000000};
  /*# pemu_top.vhdl:153:9 */
  engine_Brtl \eng_g[0]_u_eng  (
    .clk(clk),
    .rst_n(rst_n),
    .\cfg[in_base] (n91),
    .\cfg[out_base] (n92),
    .\cfg[set_base] (n93),
    .\cfg[side_base] (n94),
    .\cfg[jmp_pin] (n95),
    .\cfg[out_count] (n96),
    .\cfg[set_count] (n97),
    .\cfg[side_n] (n98),
    .\cfg[side_opt] (n99),
    .\cfg[in_right] (n100),
    .\cfg[out_right] (n101),
    .\cfg[pair] (n102),
    .\cfg[wrap_top] (n103),
    .\cfg[wrap_bottom] (n104),
    .\cfg[push_thresh] (n105),
    .\cfg[pull_thresh] (n106),
    .\cfg[nco_inc] (n107),
    .enable(n108),
    .restart(n109),
    .start_pc(n110),
    .instr(n112),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n119),
    .tx_data(tx_word),
    .rx_pop(n121),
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
  /*# pemu_top.vhdl:153:9 */
  assign n91 = cfg[292:288]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n92 = cfg[297:293]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n93 = cfg[302:298]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n94 = cfg[307:303]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n95 = cfg[312:308]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n96 = cfg[318:313]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n97 = cfg[321:319]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n98 = cfg[323:322]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n99 = cfg[324]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n100 = cfg[325]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n101 = cfg[326]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n102 = cfg[327]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n103 = cfg[333:328]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n104 = cfg[339:334]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n105 = cfg[345:340]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n106 = cfg[351:346]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n107 = cfg[383:352]; // extract
  /*# pemu_top.vhdl:156:33 */
  assign n108 = enable[0]; // extract
  /*# pemu_top.vhdl:156:56 */
  assign n109 = restart[0]; // extract
  /*# pemu_top.vhdl:156:81 */
  assign n110 = start_pc[23:18]; // extract
  /*# pemu_top.vhdl:157:56 */
  assign n112 = instr_arr[63:48]; // extract
  /*# pemu_top.vhdl:162:35 */
  assign n119 = tx_push[0]; // extract
  /*# pemu_top.vhdl:163:33 */
  assign n121 = rx_pop[0]; // extract
  /*# pemu_top.vhdl:153:9 */
  engine_Brtl \eng_g[1]_u_eng  (
    .clk(clk),
    .rst_n(rst_n),
    .\cfg[in_base] (n127),
    .\cfg[out_base] (n128),
    .\cfg[set_base] (n129),
    .\cfg[side_base] (n130),
    .\cfg[jmp_pin] (n131),
    .\cfg[out_count] (n132),
    .\cfg[set_count] (n133),
    .\cfg[side_n] (n134),
    .\cfg[side_opt] (n135),
    .\cfg[in_right] (n136),
    .\cfg[out_right] (n137),
    .\cfg[pair] (n138),
    .\cfg[wrap_top] (n139),
    .\cfg[wrap_bottom] (n140),
    .\cfg[push_thresh] (n141),
    .\cfg[pull_thresh] (n142),
    .\cfg[nco_inc] (n143),
    .enable(n144),
    .restart(n145),
    .start_pc(n146),
    .instr(n148),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n155),
    .tx_data(tx_word),
    .rx_pop(n157),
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
  /*# pemu_top.vhdl:153:9 */
  assign n127 = cfg[196:192]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n128 = cfg[201:197]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n129 = cfg[206:202]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n130 = cfg[211:207]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n131 = cfg[216:212]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n132 = cfg[222:217]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n133 = cfg[225:223]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n134 = cfg[227:226]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n135 = cfg[228]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n136 = cfg[229]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n137 = cfg[230]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n138 = cfg[231]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n139 = cfg[237:232]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n140 = cfg[243:238]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n141 = cfg[249:244]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n142 = cfg[255:250]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n143 = cfg[287:256]; // extract
  /*# pemu_top.vhdl:156:33 */
  assign n144 = enable[1]; // extract
  /*# pemu_top.vhdl:156:56 */
  assign n145 = restart[1]; // extract
  /*# pemu_top.vhdl:156:81 */
  assign n146 = start_pc[17:12]; // extract
  /*# pemu_top.vhdl:157:56 */
  assign n148 = instr_arr[47:32]; // extract
  /*# pemu_top.vhdl:162:35 */
  assign n155 = tx_push[1]; // extract
  /*# pemu_top.vhdl:163:33 */
  assign n157 = rx_pop[1]; // extract
  /*# pemu_top.vhdl:153:9 */
  engine_Brtl \eng_g[2]_u_eng  (
    .clk(clk),
    .rst_n(rst_n),
    .\cfg[in_base] (n163),
    .\cfg[out_base] (n164),
    .\cfg[set_base] (n165),
    .\cfg[side_base] (n166),
    .\cfg[jmp_pin] (n167),
    .\cfg[out_count] (n168),
    .\cfg[set_count] (n169),
    .\cfg[side_n] (n170),
    .\cfg[side_opt] (n171),
    .\cfg[in_right] (n172),
    .\cfg[out_right] (n173),
    .\cfg[pair] (n174),
    .\cfg[wrap_top] (n175),
    .\cfg[wrap_bottom] (n176),
    .\cfg[push_thresh] (n177),
    .\cfg[pull_thresh] (n178),
    .\cfg[nco_inc] (n179),
    .enable(n180),
    .restart(n181),
    .start_pc(n182),
    .instr(n184),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n191),
    .tx_data(tx_word),
    .rx_pop(n193),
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
  /*# pemu_top.vhdl:153:9 */
  assign n163 = cfg[100:96]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n164 = cfg[105:101]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n165 = cfg[110:106]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n166 = cfg[115:111]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n167 = cfg[120:116]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n168 = cfg[126:121]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n169 = cfg[129:127]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n170 = cfg[131:130]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n171 = cfg[132]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n172 = cfg[133]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n173 = cfg[134]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n174 = cfg[135]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n175 = cfg[141:136]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n176 = cfg[147:142]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n177 = cfg[153:148]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n178 = cfg[159:154]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n179 = cfg[191:160]; // extract
  /*# pemu_top.vhdl:156:33 */
  assign n180 = enable[2]; // extract
  /*# pemu_top.vhdl:156:56 */
  assign n181 = restart[2]; // extract
  /*# pemu_top.vhdl:156:81 */
  assign n182 = start_pc[11:6]; // extract
  /*# pemu_top.vhdl:157:56 */
  assign n184 = instr_arr[31:16]; // extract
  /*# pemu_top.vhdl:162:35 */
  assign n191 = tx_push[2]; // extract
  /*# pemu_top.vhdl:163:33 */
  assign n193 = rx_pop[2]; // extract
  /*# pemu_top.vhdl:153:9 */
  engine_Brtl \eng_g[3]_u_eng  (
    .clk(clk),
    .rst_n(rst_n),
    .\cfg[in_base] (n199),
    .\cfg[out_base] (n200),
    .\cfg[set_base] (n201),
    .\cfg[side_base] (n202),
    .\cfg[jmp_pin] (n203),
    .\cfg[out_count] (n204),
    .\cfg[set_count] (n205),
    .\cfg[side_n] (n206),
    .\cfg[side_opt] (n207),
    .\cfg[in_right] (n208),
    .\cfg[out_right] (n209),
    .\cfg[pair] (n210),
    .\cfg[wrap_top] (n211),
    .\cfg[wrap_bottom] (n212),
    .\cfg[push_thresh] (n213),
    .\cfg[pull_thresh] (n214),
    .\cfg[nco_inc] (n215),
    .enable(n216),
    .restart(n217),
    .start_pc(n218),
    .instr(n220),
    .vis(s2),
    .prev(s3),
    .pins_now(pin_out),
    .tb24(tb24),
    .irq_in(irq),
    .tx_push(n227),
    .tx_data(tx_word),
    .rx_pop(n229),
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
  /*# pemu_top.vhdl:153:9 */
  assign n199 = cfg[4:0]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n200 = cfg[9:5]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n201 = cfg[14:10]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n202 = cfg[19:15]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n203 = cfg[24:20]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n204 = cfg[30:25]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n205 = cfg[33:31]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n206 = cfg[35:34]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n207 = cfg[36]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n208 = cfg[37]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n209 = cfg[38]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n210 = cfg[39]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n211 = cfg[45:40]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n212 = cfg[51:46]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n213 = cfg[57:52]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n214 = cfg[63:58]; // extract
  /*# pemu_top.vhdl:153:9 */
  assign n215 = cfg[95:64]; // extract
  /*# pemu_top.vhdl:156:33 */
  assign n216 = enable[3]; // extract
  /*# pemu_top.vhdl:156:56 */
  assign n217 = restart[3]; // extract
  /*# pemu_top.vhdl:156:81 */
  assign n218 = start_pc[5:0]; // extract
  /*# pemu_top.vhdl:157:56 */
  assign n220 = instr_arr[15:0]; // extract
  /*# pemu_top.vhdl:162:35 */
  assign n227 = tx_push[3]; // extract
  /*# pemu_top.vhdl:163:33 */
  assign n229 = rx_pop[3]; // extract
  /*# pemu_top.vhdl:168:63 */
  assign n234 = addr[6:5]; // extract
  /*# pemu_top.vhdl:168:48 */
  assign n237 = 2'b11 - n234;
  /*# pemu_top.vhdl:168:31 */
  assign n240 = {wdat, n1894};
  /*# pemu_top.vhdl:109:13 */
  assign n248 = addr[15:8]; // extract
  /*# pemu_top.vhdl:109:27 */
  assign n250 = n248 == 8'b10000001;
  /*# pemu_top.vhdl:109:40 */
  assign n251 = addr[7]; // extract
  /*# pemu_top.vhdl:109:44 */
  assign n252 = ~n251;
  /*# pemu_top.vhdl:109:35 */
  assign n253 = n252 & n250;
  /*# pemu_top.vhdl:110:32 */
  assign n254 = addr[6:5]; // extract
  /*# pemu_top.vhdl:110:20 */
  assign n255 = {29'b0, n254};  // uext
  /*# pemu_top.vhdl:110:13 */
  assign n256 = {1'b0, n255};  // uext
  /*# pemu_top.vhdl:109:9 */
  assign n259 = n253 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:109:9 */
  assign n265 = n253 ? n256 : 32'bX;
  /*# pemu_top.vhdl:112:9 */
  assign n271 = n259 ? 32'b11111111111111111111111111111111 : n265;
  /*# pemu_top.vhdl:177:14 */
  assign n273 = $signed(n271) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:178:33 */
  assign n274 = addr[4:0]; // extract
  /*# pemu_top.vhdl:178:46 */
  assign n275 = {26'b0, n274};  // uext
  /*# pemu_top.vhdl:178:46 */
  assign n277 = n275 == 31'b0000000000000000000000000001001;
  /*# pemu_top.vhdl:178:25 */
  assign n278 = n277 & we;
  /*# pemu_top.vhdl:179:25 */
  assign n279 = n271[1:0];  // trunc
  /*# pemu_top.vhdl:178:13 */
  assign n285 = n278 ? n1911 : 4'b0000;
  /*# pemu_top.vhdl:181:33 */
  assign n286 = addr[4:0]; // extract
  /*# pemu_top.vhdl:181:46 */
  assign n287 = {26'b0, n286};  // uext
  /*# pemu_top.vhdl:181:46 */
  assign n289 = n287 == 31'b0000000000000000000000000001010;
  /*# pemu_top.vhdl:181:25 */
  assign n290 = n289 & re;
  /*# pemu_top.vhdl:182:24 */
  assign n291 = n271[1:0];  // trunc
  /*# pemu_top.vhdl:181:13 */
  assign n297 = n290 ? n1928 : 4'b0000;
  /*# pemu_top.vhdl:184:33 */
  assign n298 = addr[4:0]; // extract
  /*# pemu_top.vhdl:184:46 */
  assign n299 = {26'b0, n298};  // uext
  /*# pemu_top.vhdl:184:46 */
  assign n301 = n299 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:184:25 */
  assign n302 = n301 & we;
  /*# pemu_top.vhdl:185:25 */
  assign n303 = n271[1:0];  // trunc
  /*# pemu_top.vhdl:185:35 */
  assign n305 = wdat[1]; // extract
  /*# pemu_top.vhdl:184:13 */
  assign n309 = n302 ? n1945 : 4'b0000;
  /*# pemu_top.vhdl:177:9 */
  assign n311 = n273 ? n309 : 4'b0000;
  /*# pemu_top.vhdl:177:9 */
  assign n314 = n273 ? n285 : 4'b0000;
  /*# pemu_top.vhdl:177:9 */
  assign n317 = n273 ? n297 : 4'b0000;
  /*# pemu_top.vhdl:197:22 */
  assign n327 = ~rst_n;
  /*# pemu_top.vhdl:212:26 */
  assign n329 = tb + 48'b000000000000000000000000000000000000000000000001;
  /*# pemu_top.vhdl:219:40 */
  assign n330 = om[127:96]; // extract
  /*# pemu_top.vhdl:219:34 */
  assign n331 = ~n330;
  /*# pemu_top.vhdl:219:30 */
  assign n332 = pin_out & n331;
  /*# pemu_top.vhdl:219:51 */
  assign n333 = ov[127:96]; // extract
  /*# pemu_top.vhdl:219:61 */
  assign n334 = om[127:96]; // extract
  /*# pemu_top.vhdl:219:55 */
  assign n335 = n333 & n334;
  /*# pemu_top.vhdl:219:45 */
  assign n336 = n332 | n335;
  /*# pemu_top.vhdl:220:41 */
  assign n337 = dm[127:96]; // extract
  /*# pemu_top.vhdl:220:35 */
  assign n338 = ~n337;
  /*# pemu_top.vhdl:220:31 */
  assign n339 = pin_dir & n338;
  /*# pemu_top.vhdl:220:52 */
  assign n340 = dv[127:96]; // extract
  /*# pemu_top.vhdl:220:62 */
  assign n341 = dm[127:96]; // extract
  /*# pemu_top.vhdl:220:56 */
  assign n342 = n340 & n341;
  /*# pemu_top.vhdl:220:46 */
  assign n343 = n339 | n342;
  /*# pemu_top.vhdl:221:41 */
  assign n344 = iset[31:24]; // extract
  /*# pemu_top.vhdl:221:34 */
  assign n345 = irq | n344;
  /*# pemu_top.vhdl:219:40 */
  assign n346 = om[95:64]; // extract
  /*# pemu_top.vhdl:219:34 */
  assign n347 = ~n346;
  /*# pemu_top.vhdl:219:30 */
  assign n348 = n336 & n347;
  /*# pemu_top.vhdl:219:51 */
  assign n349 = ov[95:64]; // extract
  /*# pemu_top.vhdl:219:61 */
  assign n350 = om[95:64]; // extract
  /*# pemu_top.vhdl:219:55 */
  assign n351 = n349 & n350;
  /*# pemu_top.vhdl:219:45 */
  assign n352 = n348 | n351;
  /*# pemu_top.vhdl:220:41 */
  assign n353 = dm[95:64]; // extract
  /*# pemu_top.vhdl:220:35 */
  assign n354 = ~n353;
  /*# pemu_top.vhdl:220:31 */
  assign n355 = n343 & n354;
  /*# pemu_top.vhdl:220:52 */
  assign n356 = dv[95:64]; // extract
  /*# pemu_top.vhdl:220:62 */
  assign n357 = dm[95:64]; // extract
  /*# pemu_top.vhdl:220:56 */
  assign n358 = n356 & n357;
  /*# pemu_top.vhdl:220:46 */
  assign n359 = n355 | n358;
  /*# pemu_top.vhdl:221:41 */
  assign n360 = iset[23:16]; // extract
  /*# pemu_top.vhdl:221:34 */
  assign n361 = n345 | n360;
  /*# pemu_top.vhdl:219:40 */
  assign n362 = om[63:32]; // extract
  /*# pemu_top.vhdl:219:34 */
  assign n363 = ~n362;
  /*# pemu_top.vhdl:219:30 */
  assign n364 = n352 & n363;
  /*# pemu_top.vhdl:219:51 */
  assign n365 = ov[63:32]; // extract
  /*# pemu_top.vhdl:219:61 */
  assign n366 = om[63:32]; // extract
  /*# pemu_top.vhdl:219:55 */
  assign n367 = n365 & n366;
  /*# pemu_top.vhdl:219:45 */
  assign n368 = n364 | n367;
  /*# pemu_top.vhdl:220:41 */
  assign n369 = dm[63:32]; // extract
  /*# pemu_top.vhdl:220:35 */
  assign n370 = ~n369;
  /*# pemu_top.vhdl:220:31 */
  assign n371 = n359 & n370;
  /*# pemu_top.vhdl:220:52 */
  assign n372 = dv[63:32]; // extract
  /*# pemu_top.vhdl:220:62 */
  assign n373 = dm[63:32]; // extract
  /*# pemu_top.vhdl:220:56 */
  assign n374 = n372 & n373;
  /*# pemu_top.vhdl:220:46 */
  assign n375 = n371 | n374;
  /*# pemu_top.vhdl:221:41 */
  assign n376 = iset[15:8]; // extract
  /*# pemu_top.vhdl:221:34 */
  assign n377 = n361 | n376;
  /*# pemu_top.vhdl:219:40 */
  assign n378 = om[31:0]; // extract
  /*# pemu_top.vhdl:219:34 */
  assign n379 = ~n378;
  /*# pemu_top.vhdl:219:30 */
  assign n380 = n368 & n379;
  /*# pemu_top.vhdl:219:51 */
  assign n381 = ov[31:0]; // extract
  /*# pemu_top.vhdl:219:61 */
  assign n382 = om[31:0]; // extract
  /*# pemu_top.vhdl:219:55 */
  assign n383 = n381 & n382;
  /*# pemu_top.vhdl:219:45 */
  assign n384 = n380 | n383;
  /*# pemu_top.vhdl:220:41 */
  assign n385 = dm[31:0]; // extract
  /*# pemu_top.vhdl:220:35 */
  assign n386 = ~n385;
  /*# pemu_top.vhdl:220:31 */
  assign n387 = n375 & n386;
  /*# pemu_top.vhdl:220:52 */
  assign n388 = dv[31:0]; // extract
  /*# pemu_top.vhdl:220:62 */
  assign n389 = dm[31:0]; // extract
  /*# pemu_top.vhdl:220:56 */
  assign n390 = n388 & n389;
  /*# pemu_top.vhdl:220:46 */
  assign n391 = n387 | n390;
  /*# pemu_top.vhdl:221:41 */
  assign n392 = iset[7:0]; // extract
  /*# pemu_top.vhdl:221:34 */
  assign n393 = n377 | n392;
  /*# pemu_top.vhdl:224:46 */
  assign n394 = iclr[31:24]; // extract
  /*# pemu_top.vhdl:224:38 */
  assign n395 = ~n394;
  /*# pemu_top.vhdl:224:34 */
  assign n396 = n393 & n395;
  /*# pemu_top.vhdl:224:46 */
  assign n397 = iclr[23:16]; // extract
  /*# pemu_top.vhdl:224:38 */
  assign n398 = ~n397;
  /*# pemu_top.vhdl:224:34 */
  assign n399 = n396 & n398;
  /*# pemu_top.vhdl:224:46 */
  assign n400 = iclr[15:8]; // extract
  /*# pemu_top.vhdl:224:38 */
  assign n401 = ~n400;
  /*# pemu_top.vhdl:224:34 */
  assign n402 = n399 & n401;
  /*# pemu_top.vhdl:224:46 */
  assign n403 = iclr[7:0]; // extract
  /*# pemu_top.vhdl:224:38 */
  assign n404 = ~n403;
  /*# pemu_top.vhdl:224:34 */
  assign n405 = n402 & n404;
  /*# pemu_top.vhdl:228:26 */
  assign n406 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:229:25 */
  assign n408 = n406 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:230:25 */
  assign n410 = n406 == 31'b0000000000000001000000000010000;
  /*# pemu_top.vhdl:231:62 */
  assign n411 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:231:25 */
  assign n413 = n406 == 31'b0000000000000001000000000010001;
  /*# pemu_top.vhdl:232:25 */
  assign n415 = n406 == 31'b0000000000000001000000000010010;
  /*# pemu_top.vhdl:233:63 */
  assign n416 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:233:25 */
  assign n418 = n406 == 31'b0000000000000001000000000010011;
  /*# pemu_top.vhdl:234:25 */
  assign n420 = n406 == 31'b0000000000000001000000000010100;
  /*# pemu_top.vhdl:235:67 */
  assign n421 = wdat[1:0]; // extract
  /*# pemu_top.vhdl:235:25 */
  assign n423 = n406 == 31'b0000000000000001000000000010101;
  /*# pemu_top.vhdl:236:56 */
  assign n424 = wdat[3:0]; // extract
  /*# pemu_top.vhdl:236:25 */
  assign n426 = n406 == 31'b0000000000000001000000000010110;
  /*# pemu_top.vhdl:228:21 */
  assign n427 = {n426, n423, n420, n418, n415, n413, n410, n408};
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n428 = scratch;
      8'b01000000: n428 = scratch;
      8'b00100000: n428 = scratch;
      8'b00010000: n428 = scratch;
      8'b00001000: n428 = scratch;
      8'b00000100: n428 = scratch;
      8'b00000010: n428 = scratch;
      8'b00000001: n428 = wdat;
      default: n428 = scratch;
    endcase
  /*# pemu_top.vhdl:66:30 */
  assign n429 = pin_od[15:0]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n430 = n429;
      8'b01000000: n430 = n429;
      8'b00100000: n430 = wdat;
      8'b00010000: n430 = n429;
      8'b00001000: n430 = n429;
      8'b00000100: n430 = n429;
      8'b00000010: n430 = n429;
      8'b00000001: n430 = n429;
      default: n430 = n429;
    endcase
  /*# pemu_top.vhdl:66:30 */
  assign n431 = pin_od[17:16]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n432 = n431;
      8'b01000000: n432 = n421;
      8'b00100000: n432 = n431;
      8'b00010000: n432 = n431;
      8'b00001000: n432 = n431;
      8'b00000100: n432 = n431;
      8'b00000010: n432 = n431;
      8'b00000001: n432 = n431;
      default: n432 = n431;
    endcase
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n433 = n424;
      8'b01000000: n433 = enable;
      8'b00100000: n433 = enable;
      8'b00010000: n433 = enable;
      8'b00001000: n433 = enable;
      8'b00000100: n433 = enable;
      8'b00000010: n433 = enable;
      8'b00000001: n433 = enable;
      default: n433 = enable;
    endcase
  /*# pemu_top.vhdl:191:18 */
  assign n434 = n384[15:0]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n435 = n434;
      8'b01000000: n435 = n434;
      8'b00100000: n435 = n434;
      8'b00010000: n435 = n434;
      8'b00001000: n435 = n434;
      8'b00000100: n435 = n434;
      8'b00000010: n435 = wdat;
      8'b00000001: n435 = n434;
      default: n435 = n434;
    endcase
  /*# pemu_top.vhdl:191:18 */
  assign n436 = n384[17:16]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n437 = n436;
      8'b01000000: n437 = n436;
      8'b00100000: n437 = n436;
      8'b00010000: n437 = n436;
      8'b00001000: n437 = n436;
      8'b00000100: n437 = n411;
      8'b00000010: n437 = n436;
      8'b00000001: n437 = n436;
      default: n437 = n436;
    endcase
  /*# pemu_top.vhdl:191:21 */
  assign n438 = n391[15:0]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n439 = n438;
      8'b01000000: n439 = n438;
      8'b00100000: n439 = n438;
      8'b00010000: n439 = n438;
      8'b00001000: n439 = wdat;
      8'b00000100: n439 = n438;
      8'b00000010: n439 = n438;
      8'b00000001: n439 = n438;
      default: n439 = n438;
    endcase
  /*# pemu_top.vhdl:191:21 */
  assign n440 = n391[17:16]; // extract
  /*# pemu_top.vhdl:228:21 */
  always @*
    case (n427)
      8'b10000000: n441 = n440;
      8'b01000000: n441 = n440;
      8'b00100000: n441 = n440;
      8'b00010000: n441 = n416;
      8'b00001000: n441 = n440;
      8'b00000100: n441 = n440;
      8'b00000010: n441 = n440;
      8'b00000001: n441 = n440;
      default: n441 = n440;
    endcase
  /*# pemu_top.vhdl:109:13 */
  assign n447 = addr[15:8]; // extract
  /*# pemu_top.vhdl:109:27 */
  assign n449 = n447 == 8'b10000001;
  /*# pemu_top.vhdl:109:40 */
  assign n450 = addr[7]; // extract
  /*# pemu_top.vhdl:109:44 */
  assign n451 = ~n450;
  /*# pemu_top.vhdl:109:35 */
  assign n452 = n451 & n449;
  /*# pemu_top.vhdl:110:32 */
  assign n453 = addr[6:5]; // extract
  /*# pemu_top.vhdl:110:20 */
  assign n454 = {29'b0, n453};  // uext
  /*# pemu_top.vhdl:110:13 */
  assign n455 = {1'b0, n454};  // uext
  /*# pemu_top.vhdl:109:9 */
  assign n458 = n452 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:109:9 */
  assign n464 = n452 ? n455 : 32'bX;
  /*# pemu_top.vhdl:112:9 */
  assign n470 = n458 ? 32'b11111111111111111111111111111111 : n464;
  /*# pemu_top.vhdl:240:26 */
  assign n472 = $signed(n470) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:241:45 */
  assign n473 = addr[4:0]; // extract
  /*# pemu_top.vhdl:241:30 */
  assign n474 = {26'b0, n473};  // uext
  /*# pemu_top.vhdl:243:40 */
  assign n475 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:243:52 */
  assign n477 = wdat[0]; // extract
  /*# pemu_top.vhdl:244:42 */
  assign n479 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:244:42 */
  assign n481 = 2'b11 - n479;
  /*# pemu_top.vhdl:244:49 */
  assign n483 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:242:29 */
  assign n486 = n474 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:246:37 */
  assign n487 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:246:37 */
  assign n489 = 2'b11 - n487;
  /*# pemu_top.vhdl:246:54 */
  assign n491 = wdat[4:0]; // extract
  /*# pemu_top.vhdl:247:37 */
  assign n493 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:247:37 */
  assign n495 = 2'b11 - n493;
  /*# pemu_top.vhdl:247:54 */
  assign n497 = wdat[9:5]; // extract
  /*# pemu_top.vhdl:248:37 */
  assign n499 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:248:37 */
  assign n501 = 2'b11 - n499;
  /*# pemu_top.vhdl:248:54 */
  assign n503 = wdat[15:10]; // extract
  /*# pemu_top.vhdl:245:29 */
  assign n506 = n474 == 31'b0000000000000000000000000000001;
  /*# pemu_top.vhdl:250:37 */
  assign n507 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:250:37 */
  assign n509 = 2'b11 - n507;
  /*# pemu_top.vhdl:250:54 */
  assign n511 = wdat[4:0]; // extract
  /*# pemu_top.vhdl:251:37 */
  assign n513 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:251:37 */
  assign n515 = 2'b11 - n513;
  /*# pemu_top.vhdl:251:54 */
  assign n517 = wdat[7:5]; // extract
  /*# pemu_top.vhdl:252:37 */
  assign n519 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:252:37 */
  assign n521 = 2'b11 - n519;
  /*# pemu_top.vhdl:252:54 */
  assign n523 = wdat[12:8]; // extract
  /*# pemu_top.vhdl:253:37 */
  assign n525 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:253:37 */
  assign n527 = 2'b11 - n525;
  /*# pemu_top.vhdl:253:54 */
  assign n529 = wdat[14:13]; // extract
  /*# pemu_top.vhdl:249:29 */
  assign n532 = n474 == 31'b0000000000000000000000000000010;
  /*# pemu_top.vhdl:255:37 */
  assign n533 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:255:37 */
  assign n535 = 2'b11 - n533;
  /*# pemu_top.vhdl:255:57 */
  assign n537 = wdat[0]; // extract
  /*# pemu_top.vhdl:256:37 */
  assign n539 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:256:37 */
  assign n541 = 2'b11 - n539;
  /*# pemu_top.vhdl:256:57 */
  assign n543 = wdat[1]; // extract
  /*# pemu_top.vhdl:257:37 */
  assign n545 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:257:37 */
  assign n547 = 2'b11 - n545;
  /*# pemu_top.vhdl:257:57 */
  assign n549 = wdat[2]; // extract
  /*# pemu_top.vhdl:258:37 */
  assign n551 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:258:37 */
  assign n553 = 2'b11 - n551;
  /*# pemu_top.vhdl:258:57 */
  assign n555 = wdat[3]; // extract
  /*# pemu_top.vhdl:259:37 */
  assign n557 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:259:37 */
  assign n559 = 2'b11 - n557;
  /*# pemu_top.vhdl:259:54 */
  assign n561 = wdat[8:4]; // extract
  /*# pemu_top.vhdl:254:29 */
  assign n564 = n474 == 31'b0000000000000000000000000000011;
  /*# pemu_top.vhdl:261:37 */
  assign n565 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:261:37 */
  assign n567 = 2'b11 - n565;
  /*# pemu_top.vhdl:261:56 */
  assign n569 = wdat[5:0]; // extract
  /*# pemu_top.vhdl:262:37 */
  assign n571 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:262:37 */
  assign n573 = 2'b11 - n571;
  /*# pemu_top.vhdl:262:56 */
  assign n575 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:260:29 */
  assign n578 = n474 == 31'b0000000000000000000000000000100;
  /*# pemu_top.vhdl:264:37 */
  assign n579 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:264:37 */
  assign n581 = 2'b11 - n579;
  /*# pemu_top.vhdl:264:56 */
  assign n583 = wdat[5:0]; // extract
  /*# pemu_top.vhdl:265:37 */
  assign n585 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:265:37 */
  assign n587 = 2'b11 - n585;
  /*# pemu_top.vhdl:265:56 */
  assign n589 = wdat[13:8]; // extract
  /*# pemu_top.vhdl:263:29 */
  assign n592 = n474 == 31'b0000000000000000000000000000101;
  /*# pemu_top.vhdl:266:43 */
  assign n593 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:266:43 */
  assign n595 = 2'b11 - n593;
  /*# pemu_top.vhdl:266:29 */
  assign n599 = n474 == 31'b0000000000000000000000000000110;
  /*# pemu_top.vhdl:267:43 */
  assign n600 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:267:43 */
  assign n602 = 2'b11 - n600;
  /*# pemu_top.vhdl:267:29 */
  assign n606 = n474 == 31'b0000000000000000000000000000111;
  /*# pemu_top.vhdl:268:45 */
  assign n607 = n470[1:0];  // trunc
  /*# pemu_top.vhdl:268:45 */
  assign n609 = 2'b11 - n607;
  /*# pemu_top.vhdl:268:29 */
  assign n613 = n474 == 31'b0000000000000000000000000001000;
  /*# pemu_top.vhdl:241:25 */
  assign n614 = {n613, n606, n599, n592, n578, n564, n532, n506, n486};
  /*# pemu_top.vhdl:241:25 */
  always @*
    case (n614)
      9'b100000000: n615 = cfg;
      9'b010000000: n615 = n2373;
      9'b001000000: n615 = n2352;
      9'b000100000: n615 = n2330;
      9'b000010000: n615 = n2286;
      9'b000001000: n615 = n2242;
      9'b000000100: n615 = n2132;
      9'b000000010: n615 = n2044;
      9'b000000001: n615 = cfg;
      default: n615 = cfg;
    endcase
  /*# pemu_top.vhdl:241:25 */
  always @*
    case (n614)
      9'b100000000: n616 = n433;
      9'b010000000: n616 = n433;
      9'b001000000: n616 = n433;
      9'b000100000: n616 = n433;
      9'b000010000: n616 = n433;
      9'b000001000: n616 = n433;
      9'b000000100: n616 = n433;
      9'b000000010: n616 = n433;
      9'b000000001: n616 = n1962;
      default: n616 = n433;
    endcase
  /*# pemu_top.vhdl:241:25 */
  always @*
    case (n614)
      9'b100000000: n617 = start_pc;
      9'b010000000: n617 = start_pc;
      9'b001000000: n617 = start_pc;
      9'b000100000: n617 = start_pc;
      9'b000010000: n617 = start_pc;
      9'b000001000: n617 = start_pc;
      9'b000000100: n617 = start_pc;
      9'b000000010: n617 = start_pc;
      9'b000000001: n617 = n1979;
      default: n617 = start_pc;
    endcase
  /*# pemu_top.vhdl:241:25 */
  always @*
    case (n614)
      9'b100000000: n618 = n2390;
      9'b010000000: n618 = tx_lo;
      9'b001000000: n618 = tx_lo;
      9'b000100000: n618 = tx_lo;
      9'b000010000: n618 = tx_lo;
      9'b000001000: n618 = tx_lo;
      9'b000000100: n618 = tx_lo;
      9'b000000010: n618 = tx_lo;
      9'b000000001: n618 = tx_lo;
      default: n618 = tx_lo;
    endcase
  /*# pemu_top.vhdl:227:17 */
  assign n619 = n627 ? n615 : cfg;
  /*# pemu_top.vhdl:240:21 */
  assign n620 = n472 ? n616 : n433;
  /*# pemu_top.vhdl:227:17 */
  assign n621 = n629 ? n617 : start_pc;
  /*# pemu_top.vhdl:227:17 */
  assign n622 = n630 ? n618 : tx_lo;
  /*# pemu_top.vhdl:227:17 */
  assign n623 = we ? n428 : scratch;
  /*# pemu_top.vhdl:227:17 */
  assign n624 = {n432, n430};
  /*# pemu_top.vhdl:66:30 */
  assign n625 = pin_od[17:0]; // extract
  /*# pemu_top.vhdl:227:17 */
  assign n626 = we ? n624 : n625;
  /*# pemu_top.vhdl:227:17 */
  assign n627 = n472 & we;
  /*# pemu_top.vhdl:227:17 */
  assign n628 = we ? n620 : enable;
  /*# pemu_top.vhdl:227:17 */
  assign n629 = n472 & we;
  /*# pemu_top.vhdl:227:17 */
  assign n630 = n472 & we;
  /*# pemu_top.vhdl:227:17 */
  assign n631 = {n437, n435};
  /*# pemu_top.vhdl:191:18 */
  assign n632 = n384[17:0]; // extract
  /*# pemu_top.vhdl:227:17 */
  assign n633 = we ? n631 : n632;
  /*# pemu_top.vhdl:191:18 */
  assign n634 = n384[31:18]; // extract
  /*# pemu_top.vhdl:227:17 */
  assign n635 = {n441, n439};
  /*# pemu_top.vhdl:191:21 */
  assign n636 = n391[17:0]; // extract
  /*# pemu_top.vhdl:227:17 */
  assign n637 = we ? n635 : n636;
  /*# pemu_top.vhdl:191:21 */
  assign n638 = n391[31:18]; // extract
  /*# pemu_top.vhdl:191:18 */
  assign n640 = {n634, n633};
  /*# pemu_top.vhdl:191:21 */
  assign n641 = {n638, n637};
  /*# pemu_top.vhdl:280:35 */
  assign n643 = snap == 192'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  /*# pemu_top.vhdl:99:17 */
  assign n651 = snap[23]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n654 = n651 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n656 = snap[22]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n658 = n654 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n659 = n656 ? n658 : n654;
  /*# pemu_top.vhdl:99:17 */
  assign n660 = snap[21]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n662 = n659 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n663 = n660 ? n662 : n659;
  /*# pemu_top.vhdl:99:17 */
  assign n664 = snap[20]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n666 = n663 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n667 = n664 ? n666 : n663;
  /*# pemu_top.vhdl:99:17 */
  assign n668 = snap[19]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n670 = n667 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n671 = n668 ? n670 : n667;
  /*# pemu_top.vhdl:99:17 */
  assign n672 = snap[18]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n674 = n671 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n675 = n672 ? n674 : n671;
  /*# pemu_top.vhdl:99:17 */
  assign n676 = snap[17]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n678 = n675 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n679 = n676 ? n678 : n675;
  /*# pemu_top.vhdl:99:17 */
  assign n680 = snap[16]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n682 = n679 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n683 = n680 ? n682 : n679;
  /*# pemu_top.vhdl:99:17 */
  assign n684 = snap[15]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n686 = n683 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n687 = n684 ? n686 : n683;
  /*# pemu_top.vhdl:99:17 */
  assign n688 = snap[14]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n690 = n687 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n691 = n688 ? n690 : n687;
  /*# pemu_top.vhdl:99:17 */
  assign n692 = snap[13]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n694 = n691 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n695 = n692 ? n694 : n691;
  /*# pemu_top.vhdl:99:17 */
  assign n696 = snap[12]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n698 = n695 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n699 = n696 ? n698 : n695;
  /*# pemu_top.vhdl:99:17 */
  assign n700 = snap[11]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n702 = n699 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n703 = n700 ? n702 : n699;
  /*# pemu_top.vhdl:99:17 */
  assign n704 = snap[10]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n706 = n703 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n707 = n704 ? n706 : n703;
  /*# pemu_top.vhdl:99:17 */
  assign n708 = snap[9]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n710 = n707 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n711 = n708 ? n710 : n707;
  /*# pemu_top.vhdl:99:17 */
  assign n712 = snap[8]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n714 = n711 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n715 = n712 ? n714 : n711;
  /*# pemu_top.vhdl:99:17 */
  assign n716 = snap[7]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n718 = n715 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n719 = n716 ? n718 : n715;
  /*# pemu_top.vhdl:99:17 */
  assign n720 = snap[6]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n722 = n719 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n723 = n720 ? n722 : n719;
  /*# pemu_top.vhdl:99:17 */
  assign n724 = snap[5]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n726 = n723 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n727 = n724 ? n726 : n723;
  /*# pemu_top.vhdl:99:17 */
  assign n728 = snap[4]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n730 = n727 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n731 = n728 ? n730 : n727;
  /*# pemu_top.vhdl:99:17 */
  assign n732 = snap[3]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n734 = n731 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n735 = n732 ? n734 : n731;
  /*# pemu_top.vhdl:99:17 */
  assign n736 = snap[2]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n738 = n735 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n739 = n736 ? n738 : n735;
  /*# pemu_top.vhdl:99:17 */
  assign n740 = snap[1]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n742 = n739 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n743 = n740 ? n742 : n739;
  /*# pemu_top.vhdl:99:17 */
  assign n744 = snap[0]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n746 = n743 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n747 = n744 ? n746 : n743;
  /*# pemu_top.vhdl:99:17 */
  assign n755 = snap[47]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n758 = n755 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n760 = snap[46]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n762 = n758 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n763 = n760 ? n762 : n758;
  /*# pemu_top.vhdl:99:17 */
  assign n764 = snap[45]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n766 = n763 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n767 = n764 ? n766 : n763;
  /*# pemu_top.vhdl:99:17 */
  assign n768 = snap[44]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n770 = n767 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n771 = n768 ? n770 : n767;
  /*# pemu_top.vhdl:99:17 */
  assign n772 = snap[43]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n774 = n771 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n775 = n772 ? n774 : n771;
  /*# pemu_top.vhdl:99:17 */
  assign n776 = snap[42]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n778 = n775 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n779 = n776 ? n778 : n775;
  /*# pemu_top.vhdl:99:17 */
  assign n780 = snap[41]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n782 = n779 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n783 = n780 ? n782 : n779;
  /*# pemu_top.vhdl:99:17 */
  assign n784 = snap[40]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n786 = n783 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n787 = n784 ? n786 : n783;
  /*# pemu_top.vhdl:99:17 */
  assign n788 = snap[39]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n790 = n787 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n791 = n788 ? n790 : n787;
  /*# pemu_top.vhdl:99:17 */
  assign n792 = snap[38]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n794 = n791 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n795 = n792 ? n794 : n791;
  /*# pemu_top.vhdl:99:17 */
  assign n796 = snap[37]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n798 = n795 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n799 = n796 ? n798 : n795;
  /*# pemu_top.vhdl:99:17 */
  assign n800 = snap[36]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n802 = n799 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n803 = n800 ? n802 : n799;
  /*# pemu_top.vhdl:99:17 */
  assign n804 = snap[35]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n806 = n803 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n807 = n804 ? n806 : n803;
  /*# pemu_top.vhdl:99:17 */
  assign n808 = snap[34]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n810 = n807 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n811 = n808 ? n810 : n807;
  /*# pemu_top.vhdl:99:17 */
  assign n812 = snap[33]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n814 = n811 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n815 = n812 ? n814 : n811;
  /*# pemu_top.vhdl:99:17 */
  assign n816 = snap[32]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n818 = n815 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n819 = n816 ? n818 : n815;
  /*# pemu_top.vhdl:99:17 */
  assign n820 = snap[31]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n822 = n819 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n823 = n820 ? n822 : n819;
  /*# pemu_top.vhdl:99:17 */
  assign n824 = snap[30]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n826 = n823 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n827 = n824 ? n826 : n823;
  /*# pemu_top.vhdl:99:17 */
  assign n828 = snap[29]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n830 = n827 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n831 = n828 ? n830 : n827;
  /*# pemu_top.vhdl:99:17 */
  assign n832 = snap[28]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n834 = n831 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n835 = n832 ? n834 : n831;
  /*# pemu_top.vhdl:99:17 */
  assign n836 = snap[27]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n838 = n835 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n839 = n836 ? n838 : n835;
  /*# pemu_top.vhdl:99:17 */
  assign n840 = snap[26]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n842 = n839 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n843 = n840 ? n842 : n839;
  /*# pemu_top.vhdl:99:17 */
  assign n844 = snap[25]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n846 = n843 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n847 = n844 ? n846 : n843;
  /*# pemu_top.vhdl:99:17 */
  assign n848 = snap[24]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n850 = n847 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n851 = n848 ? n850 : n847;
  /*# pemu_top.vhdl:99:17 */
  assign n859 = snap[71]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n862 = n859 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n864 = snap[70]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n866 = n862 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n867 = n864 ? n866 : n862;
  /*# pemu_top.vhdl:99:17 */
  assign n868 = snap[69]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n870 = n867 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n871 = n868 ? n870 : n867;
  /*# pemu_top.vhdl:99:17 */
  assign n872 = snap[68]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n874 = n871 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n875 = n872 ? n874 : n871;
  /*# pemu_top.vhdl:99:17 */
  assign n876 = snap[67]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n878 = n875 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n879 = n876 ? n878 : n875;
  /*# pemu_top.vhdl:99:17 */
  assign n880 = snap[66]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n882 = n879 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n883 = n880 ? n882 : n879;
  /*# pemu_top.vhdl:99:17 */
  assign n884 = snap[65]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n886 = n883 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n887 = n884 ? n886 : n883;
  /*# pemu_top.vhdl:99:17 */
  assign n888 = snap[64]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n890 = n887 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n891 = n888 ? n890 : n887;
  /*# pemu_top.vhdl:99:17 */
  assign n892 = snap[63]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n894 = n891 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n895 = n892 ? n894 : n891;
  /*# pemu_top.vhdl:99:17 */
  assign n896 = snap[62]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n898 = n895 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n899 = n896 ? n898 : n895;
  /*# pemu_top.vhdl:99:17 */
  assign n900 = snap[61]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n902 = n899 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n903 = n900 ? n902 : n899;
  /*# pemu_top.vhdl:99:17 */
  assign n904 = snap[60]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n906 = n903 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n907 = n904 ? n906 : n903;
  /*# pemu_top.vhdl:99:17 */
  assign n908 = snap[59]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n910 = n907 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n911 = n908 ? n910 : n907;
  /*# pemu_top.vhdl:99:17 */
  assign n912 = snap[58]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n914 = n911 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n915 = n912 ? n914 : n911;
  /*# pemu_top.vhdl:99:17 */
  assign n916 = snap[57]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n918 = n915 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n919 = n916 ? n918 : n915;
  /*# pemu_top.vhdl:99:17 */
  assign n920 = snap[56]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n922 = n919 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n923 = n920 ? n922 : n919;
  /*# pemu_top.vhdl:99:17 */
  assign n924 = snap[55]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n926 = n923 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n927 = n924 ? n926 : n923;
  /*# pemu_top.vhdl:99:17 */
  assign n928 = snap[54]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n930 = n927 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n931 = n928 ? n930 : n927;
  /*# pemu_top.vhdl:99:17 */
  assign n932 = snap[53]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n934 = n931 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n935 = n932 ? n934 : n931;
  /*# pemu_top.vhdl:99:17 */
  assign n936 = snap[52]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n938 = n935 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n939 = n936 ? n938 : n935;
  /*# pemu_top.vhdl:99:17 */
  assign n940 = snap[51]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n942 = n939 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n943 = n940 ? n942 : n939;
  /*# pemu_top.vhdl:99:17 */
  assign n944 = snap[50]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n946 = n943 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n947 = n944 ? n946 : n943;
  /*# pemu_top.vhdl:99:17 */
  assign n948 = snap[49]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n950 = n947 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n951 = n948 ? n950 : n947;
  /*# pemu_top.vhdl:99:17 */
  assign n952 = snap[48]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n954 = n951 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n955 = n952 ? n954 : n951;
  /*# pemu_top.vhdl:99:17 */
  assign n963 = snap[95]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n966 = n963 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n968 = snap[94]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n970 = n966 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n971 = n968 ? n970 : n966;
  /*# pemu_top.vhdl:99:17 */
  assign n972 = snap[93]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n974 = n971 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n975 = n972 ? n974 : n971;
  /*# pemu_top.vhdl:99:17 */
  assign n976 = snap[92]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n978 = n975 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n979 = n976 ? n978 : n975;
  /*# pemu_top.vhdl:99:17 */
  assign n980 = snap[91]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n982 = n979 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n983 = n980 ? n982 : n979;
  /*# pemu_top.vhdl:99:17 */
  assign n984 = snap[90]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n986 = n983 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n987 = n984 ? n986 : n983;
  /*# pemu_top.vhdl:99:17 */
  assign n988 = snap[89]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n990 = n987 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n991 = n988 ? n990 : n987;
  /*# pemu_top.vhdl:99:17 */
  assign n992 = snap[88]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n994 = n991 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n995 = n992 ? n994 : n991;
  /*# pemu_top.vhdl:99:17 */
  assign n996 = snap[87]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n998 = n995 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n999 = n996 ? n998 : n995;
  /*# pemu_top.vhdl:99:17 */
  assign n1000 = snap[86]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1002 = n999 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1003 = n1000 ? n1002 : n999;
  /*# pemu_top.vhdl:99:17 */
  assign n1004 = snap[85]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1006 = n1003 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1007 = n1004 ? n1006 : n1003;
  /*# pemu_top.vhdl:99:17 */
  assign n1008 = snap[84]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1010 = n1007 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1011 = n1008 ? n1010 : n1007;
  /*# pemu_top.vhdl:99:17 */
  assign n1012 = snap[83]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1014 = n1011 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1015 = n1012 ? n1014 : n1011;
  /*# pemu_top.vhdl:99:17 */
  assign n1016 = snap[82]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1018 = n1015 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1019 = n1016 ? n1018 : n1015;
  /*# pemu_top.vhdl:99:17 */
  assign n1020 = snap[81]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1022 = n1019 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1023 = n1020 ? n1022 : n1019;
  /*# pemu_top.vhdl:99:17 */
  assign n1024 = snap[80]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1026 = n1023 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1027 = n1024 ? n1026 : n1023;
  /*# pemu_top.vhdl:99:17 */
  assign n1028 = snap[79]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1030 = n1027 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1031 = n1028 ? n1030 : n1027;
  /*# pemu_top.vhdl:99:17 */
  assign n1032 = snap[78]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1034 = n1031 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1035 = n1032 ? n1034 : n1031;
  /*# pemu_top.vhdl:99:17 */
  assign n1036 = snap[77]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1038 = n1035 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1039 = n1036 ? n1038 : n1035;
  /*# pemu_top.vhdl:99:17 */
  assign n1040 = snap[76]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1042 = n1039 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1043 = n1040 ? n1042 : n1039;
  /*# pemu_top.vhdl:99:17 */
  assign n1044 = snap[75]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1046 = n1043 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1047 = n1044 ? n1046 : n1043;
  /*# pemu_top.vhdl:99:17 */
  assign n1048 = snap[74]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1050 = n1047 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1051 = n1048 ? n1050 : n1047;
  /*# pemu_top.vhdl:99:17 */
  assign n1052 = snap[73]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1054 = n1051 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1055 = n1052 ? n1054 : n1051;
  /*# pemu_top.vhdl:99:17 */
  assign n1056 = snap[72]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1058 = n1055 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1059 = n1056 ? n1058 : n1055;
  /*# pemu_top.vhdl:99:17 */
  assign n1067 = snap[119]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n1070 = n1067 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n1072 = snap[118]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1074 = n1070 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1075 = n1072 ? n1074 : n1070;
  /*# pemu_top.vhdl:99:17 */
  assign n1076 = snap[117]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1078 = n1075 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1079 = n1076 ? n1078 : n1075;
  /*# pemu_top.vhdl:99:17 */
  assign n1080 = snap[116]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1082 = n1079 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1083 = n1080 ? n1082 : n1079;
  /*# pemu_top.vhdl:99:17 */
  assign n1084 = snap[115]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1086 = n1083 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1087 = n1084 ? n1086 : n1083;
  /*# pemu_top.vhdl:99:17 */
  assign n1088 = snap[114]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1090 = n1087 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1091 = n1088 ? n1090 : n1087;
  /*# pemu_top.vhdl:99:17 */
  assign n1092 = snap[113]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1094 = n1091 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1095 = n1092 ? n1094 : n1091;
  /*# pemu_top.vhdl:99:17 */
  assign n1096 = snap[112]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1098 = n1095 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1099 = n1096 ? n1098 : n1095;
  /*# pemu_top.vhdl:99:17 */
  assign n1100 = snap[111]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1102 = n1099 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1103 = n1100 ? n1102 : n1099;
  /*# pemu_top.vhdl:99:17 */
  assign n1104 = snap[110]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1106 = n1103 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1107 = n1104 ? n1106 : n1103;
  /*# pemu_top.vhdl:99:17 */
  assign n1108 = snap[109]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1110 = n1107 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1111 = n1108 ? n1110 : n1107;
  /*# pemu_top.vhdl:99:17 */
  assign n1112 = snap[108]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1114 = n1111 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1115 = n1112 ? n1114 : n1111;
  /*# pemu_top.vhdl:99:17 */
  assign n1116 = snap[107]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1118 = n1115 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1119 = n1116 ? n1118 : n1115;
  /*# pemu_top.vhdl:99:17 */
  assign n1120 = snap[106]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1122 = n1119 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1123 = n1120 ? n1122 : n1119;
  /*# pemu_top.vhdl:99:17 */
  assign n1124 = snap[105]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1126 = n1123 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1127 = n1124 ? n1126 : n1123;
  /*# pemu_top.vhdl:99:17 */
  assign n1128 = snap[104]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1130 = n1127 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1131 = n1128 ? n1130 : n1127;
  /*# pemu_top.vhdl:99:17 */
  assign n1132 = snap[103]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1134 = n1131 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1135 = n1132 ? n1134 : n1131;
  /*# pemu_top.vhdl:99:17 */
  assign n1136 = snap[102]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1138 = n1135 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1139 = n1136 ? n1138 : n1135;
  /*# pemu_top.vhdl:99:17 */
  assign n1140 = snap[101]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1142 = n1139 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1143 = n1140 ? n1142 : n1139;
  /*# pemu_top.vhdl:99:17 */
  assign n1144 = snap[100]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1146 = n1143 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1147 = n1144 ? n1146 : n1143;
  /*# pemu_top.vhdl:99:17 */
  assign n1148 = snap[99]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1150 = n1147 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1151 = n1148 ? n1150 : n1147;
  /*# pemu_top.vhdl:99:17 */
  assign n1152 = snap[98]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1154 = n1151 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1155 = n1152 ? n1154 : n1151;
  /*# pemu_top.vhdl:99:17 */
  assign n1156 = snap[97]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1158 = n1155 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1159 = n1156 ? n1158 : n1155;
  /*# pemu_top.vhdl:99:17 */
  assign n1160 = snap[96]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1162 = n1159 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1163 = n1160 ? n1162 : n1159;
  /*# pemu_top.vhdl:99:17 */
  assign n1171 = snap[143]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n1174 = n1171 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n1176 = snap[142]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1178 = n1174 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1179 = n1176 ? n1178 : n1174;
  /*# pemu_top.vhdl:99:17 */
  assign n1180 = snap[141]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1182 = n1179 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1183 = n1180 ? n1182 : n1179;
  /*# pemu_top.vhdl:99:17 */
  assign n1184 = snap[140]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1186 = n1183 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1187 = n1184 ? n1186 : n1183;
  /*# pemu_top.vhdl:99:17 */
  assign n1188 = snap[139]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1190 = n1187 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1191 = n1188 ? n1190 : n1187;
  /*# pemu_top.vhdl:99:17 */
  assign n1192 = snap[138]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1194 = n1191 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1195 = n1192 ? n1194 : n1191;
  /*# pemu_top.vhdl:99:17 */
  assign n1196 = snap[137]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1198 = n1195 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1199 = n1196 ? n1198 : n1195;
  /*# pemu_top.vhdl:99:17 */
  assign n1200 = snap[136]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1202 = n1199 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1203 = n1200 ? n1202 : n1199;
  /*# pemu_top.vhdl:99:17 */
  assign n1204 = snap[135]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1206 = n1203 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1207 = n1204 ? n1206 : n1203;
  /*# pemu_top.vhdl:99:17 */
  assign n1208 = snap[134]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1210 = n1207 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1211 = n1208 ? n1210 : n1207;
  /*# pemu_top.vhdl:99:17 */
  assign n1212 = snap[133]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1214 = n1211 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1215 = n1212 ? n1214 : n1211;
  /*# pemu_top.vhdl:99:17 */
  assign n1216 = snap[132]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1218 = n1215 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1219 = n1216 ? n1218 : n1215;
  /*# pemu_top.vhdl:99:17 */
  assign n1220 = snap[131]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1222 = n1219 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1223 = n1220 ? n1222 : n1219;
  /*# pemu_top.vhdl:99:17 */
  assign n1224 = snap[130]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1226 = n1223 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1227 = n1224 ? n1226 : n1223;
  /*# pemu_top.vhdl:99:17 */
  assign n1228 = snap[129]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1230 = n1227 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1231 = n1228 ? n1230 : n1227;
  /*# pemu_top.vhdl:99:17 */
  assign n1232 = snap[128]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1234 = n1231 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1235 = n1232 ? n1234 : n1231;
  /*# pemu_top.vhdl:99:17 */
  assign n1236 = snap[127]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1238 = n1235 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1239 = n1236 ? n1238 : n1235;
  /*# pemu_top.vhdl:99:17 */
  assign n1240 = snap[126]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1242 = n1239 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1243 = n1240 ? n1242 : n1239;
  /*# pemu_top.vhdl:99:17 */
  assign n1244 = snap[125]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1246 = n1243 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1247 = n1244 ? n1246 : n1243;
  /*# pemu_top.vhdl:99:17 */
  assign n1248 = snap[124]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1250 = n1247 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1251 = n1248 ? n1250 : n1247;
  /*# pemu_top.vhdl:99:17 */
  assign n1252 = snap[123]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1254 = n1251 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1255 = n1252 ? n1254 : n1251;
  /*# pemu_top.vhdl:99:17 */
  assign n1256 = snap[122]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1258 = n1255 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1259 = n1256 ? n1258 : n1255;
  /*# pemu_top.vhdl:99:17 */
  assign n1260 = snap[121]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1262 = n1259 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1263 = n1260 ? n1262 : n1259;
  /*# pemu_top.vhdl:99:17 */
  assign n1264 = snap[120]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1266 = n1263 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1267 = n1264 ? n1266 : n1263;
  /*# pemu_top.vhdl:99:17 */
  assign n1275 = snap[167]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n1278 = n1275 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n1280 = snap[166]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1282 = n1278 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1283 = n1280 ? n1282 : n1278;
  /*# pemu_top.vhdl:99:17 */
  assign n1284 = snap[165]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1286 = n1283 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1287 = n1284 ? n1286 : n1283;
  /*# pemu_top.vhdl:99:17 */
  assign n1288 = snap[164]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1290 = n1287 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1291 = n1288 ? n1290 : n1287;
  /*# pemu_top.vhdl:99:17 */
  assign n1292 = snap[163]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1294 = n1291 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1295 = n1292 ? n1294 : n1291;
  /*# pemu_top.vhdl:99:17 */
  assign n1296 = snap[162]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1298 = n1295 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1299 = n1296 ? n1298 : n1295;
  /*# pemu_top.vhdl:99:17 */
  assign n1300 = snap[161]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1302 = n1299 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1303 = n1300 ? n1302 : n1299;
  /*# pemu_top.vhdl:99:17 */
  assign n1304 = snap[160]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1306 = n1303 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1307 = n1304 ? n1306 : n1303;
  /*# pemu_top.vhdl:99:17 */
  assign n1308 = snap[159]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1310 = n1307 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1311 = n1308 ? n1310 : n1307;
  /*# pemu_top.vhdl:99:17 */
  assign n1312 = snap[158]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1314 = n1311 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1315 = n1312 ? n1314 : n1311;
  /*# pemu_top.vhdl:99:17 */
  assign n1316 = snap[157]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1318 = n1315 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1319 = n1316 ? n1318 : n1315;
  /*# pemu_top.vhdl:99:17 */
  assign n1320 = snap[156]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1322 = n1319 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1323 = n1320 ? n1322 : n1319;
  /*# pemu_top.vhdl:99:17 */
  assign n1324 = snap[155]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1326 = n1323 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1327 = n1324 ? n1326 : n1323;
  /*# pemu_top.vhdl:99:17 */
  assign n1328 = snap[154]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1330 = n1327 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1331 = n1328 ? n1330 : n1327;
  /*# pemu_top.vhdl:99:17 */
  assign n1332 = snap[153]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1334 = n1331 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1335 = n1332 ? n1334 : n1331;
  /*# pemu_top.vhdl:99:17 */
  assign n1336 = snap[152]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1338 = n1335 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1339 = n1336 ? n1338 : n1335;
  /*# pemu_top.vhdl:99:17 */
  assign n1340 = snap[151]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1342 = n1339 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1343 = n1340 ? n1342 : n1339;
  /*# pemu_top.vhdl:99:17 */
  assign n1344 = snap[150]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1346 = n1343 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1347 = n1344 ? n1346 : n1343;
  /*# pemu_top.vhdl:99:17 */
  assign n1348 = snap[149]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1350 = n1347 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1351 = n1348 ? n1350 : n1347;
  /*# pemu_top.vhdl:99:17 */
  assign n1352 = snap[148]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1354 = n1351 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1355 = n1352 ? n1354 : n1351;
  /*# pemu_top.vhdl:99:17 */
  assign n1356 = snap[147]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1358 = n1355 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1359 = n1356 ? n1358 : n1355;
  /*# pemu_top.vhdl:99:17 */
  assign n1360 = snap[146]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1362 = n1359 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1363 = n1360 ? n1362 : n1359;
  /*# pemu_top.vhdl:99:17 */
  assign n1364 = snap[145]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1366 = n1363 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1367 = n1364 ? n1366 : n1363;
  /*# pemu_top.vhdl:99:17 */
  assign n1368 = snap[144]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1370 = n1367 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1371 = n1368 ? n1370 : n1367;
  /*# pemu_top.vhdl:99:17 */
  assign n1379 = snap[191]; // extract
  /*# pemu_top.vhdl:99:13 */
  assign n1382 = n1379 ? 5'b00001 : 5'b00000;
  /*# pemu_top.vhdl:99:17 */
  assign n1384 = snap[190]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1386 = n1382 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1387 = n1384 ? n1386 : n1382;
  /*# pemu_top.vhdl:99:17 */
  assign n1388 = snap[189]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1390 = n1387 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1391 = n1388 ? n1390 : n1387;
  /*# pemu_top.vhdl:99:17 */
  assign n1392 = snap[188]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1394 = n1391 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1395 = n1392 ? n1394 : n1391;
  /*# pemu_top.vhdl:99:17 */
  assign n1396 = snap[187]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1398 = n1395 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1399 = n1396 ? n1398 : n1395;
  /*# pemu_top.vhdl:99:17 */
  assign n1400 = snap[186]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1402 = n1399 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1403 = n1400 ? n1402 : n1399;
  /*# pemu_top.vhdl:99:17 */
  assign n1404 = snap[185]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1406 = n1403 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1407 = n1404 ? n1406 : n1403;
  /*# pemu_top.vhdl:99:17 */
  assign n1408 = snap[184]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1410 = n1407 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1411 = n1408 ? n1410 : n1407;
  /*# pemu_top.vhdl:99:17 */
  assign n1412 = snap[183]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1414 = n1411 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1415 = n1412 ? n1414 : n1411;
  /*# pemu_top.vhdl:99:17 */
  assign n1416 = snap[182]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1418 = n1415 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1419 = n1416 ? n1418 : n1415;
  /*# pemu_top.vhdl:99:17 */
  assign n1420 = snap[181]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1422 = n1419 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1423 = n1420 ? n1422 : n1419;
  /*# pemu_top.vhdl:99:17 */
  assign n1424 = snap[180]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1426 = n1423 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1427 = n1424 ? n1426 : n1423;
  /*# pemu_top.vhdl:99:17 */
  assign n1428 = snap[179]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1430 = n1427 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1431 = n1428 ? n1430 : n1427;
  /*# pemu_top.vhdl:99:17 */
  assign n1432 = snap[178]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1434 = n1431 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1435 = n1432 ? n1434 : n1431;
  /*# pemu_top.vhdl:99:17 */
  assign n1436 = snap[177]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1438 = n1435 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1439 = n1436 ? n1438 : n1435;
  /*# pemu_top.vhdl:99:17 */
  assign n1440 = snap[176]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1442 = n1439 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1443 = n1440 ? n1442 : n1439;
  /*# pemu_top.vhdl:99:17 */
  assign n1444 = snap[175]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1446 = n1443 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1447 = n1444 ? n1446 : n1443;
  /*# pemu_top.vhdl:99:17 */
  assign n1448 = snap[174]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1450 = n1447 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1451 = n1448 ? n1450 : n1447;
  /*# pemu_top.vhdl:99:17 */
  assign n1452 = snap[173]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1454 = n1451 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1455 = n1452 ? n1454 : n1451;
  /*# pemu_top.vhdl:99:17 */
  assign n1456 = snap[172]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1458 = n1455 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1459 = n1456 ? n1458 : n1455;
  /*# pemu_top.vhdl:99:17 */
  assign n1460 = snap[171]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1462 = n1459 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1463 = n1460 ? n1462 : n1459;
  /*# pemu_top.vhdl:99:17 */
  assign n1464 = snap[170]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1466 = n1463 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1467 = n1464 ? n1466 : n1463;
  /*# pemu_top.vhdl:99:17 */
  assign n1468 = snap[169]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1470 = n1467 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1471 = n1468 ? n1470 : n1467;
  /*# pemu_top.vhdl:99:17 */
  assign n1472 = snap[168]; // extract
  /*# pemu_top.vhdl:100:24 */
  assign n1474 = n1471 + 5'b00001;
  /*# pemu_top.vhdl:99:13 */
  assign n1475 = n1472 ? n1474 : n1471;
  /*# pemu_top.vhdl:282:17 */
  assign n1477 = armed ? 1'b0 : armed;
  /*# pemu_top.vhdl:282:17 */
  assign n1480 = armed ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:282:17 */
  assign n1481 = {n747, n851, n955, n1059, n1163, n1267, n1371, n1475};
  /*# pemu_top.vhdl:282:17 */
  assign n1482 = armed ? n1481 : grp;
  /*# pemu_top.vhdl:280:17 */
  assign n1484 = n643 ? 1'b1 : n1477;
  /*# pemu_top.vhdl:280:17 */
  assign n1486 = n643 ? 1'b0 : n1480;
  /*# pemu_top.vhdl:280:17 */
  assign n1488 = n643 ? grp : n1482;
  /*# pemu_top.vhdl:290:39 */
  assign n1489 = grp[39:35]; // extract
  /*# pemu_top.vhdl:290:29 */
  assign n1490 = {11'b0, n1489};  // uext
  /*# pemu_top.vhdl:290:53 */
  assign n1491 = grp[34:30]; // extract
  /*# pemu_top.vhdl:290:48 */
  assign n1492 = {11'b0, n1491};  // uext
  /*# pemu_top.vhdl:290:48 */
  assign n1493 = n1490 + n1492;
  /*# pemu_top.vhdl:290:62 */
  assign n1494 = grp[29:25]; // extract
  /*# pemu_top.vhdl:290:57 */
  assign n1495 = {11'b0, n1494};  // uext
  /*# pemu_top.vhdl:290:57 */
  assign n1496 = n1493 + n1495;
  /*# pemu_top.vhdl:290:71 */
  assign n1497 = grp[24:20]; // extract
  /*# pemu_top.vhdl:290:66 */
  assign n1498 = {11'b0, n1497};  // uext
  /*# pemu_top.vhdl:290:66 */
  assign n1499 = n1496 + n1498;
  /*# pemu_top.vhdl:291:32 */
  assign n1500 = grp[19:15]; // extract
  /*# pemu_top.vhdl:291:27 */
  assign n1501 = {11'b0, n1500};  // uext
  /*# pemu_top.vhdl:291:27 */
  assign n1502 = n1499 + n1501;
  /*# pemu_top.vhdl:291:41 */
  assign n1503 = grp[14:10]; // extract
  /*# pemu_top.vhdl:291:36 */
  assign n1504 = {11'b0, n1503};  // uext
  /*# pemu_top.vhdl:291:36 */
  assign n1505 = n1502 + n1504;
  /*# pemu_top.vhdl:291:50 */
  assign n1506 = grp[9:5]; // extract
  /*# pemu_top.vhdl:291:45 */
  assign n1507 = {11'b0, n1506};  // uext
  /*# pemu_top.vhdl:291:45 */
  assign n1508 = n1505 + n1507;
  /*# pemu_top.vhdl:291:59 */
  assign n1509 = grp[4:0]; // extract
  /*# pemu_top.vhdl:291:54 */
  assign n1510 = {11'b0, n1509};  // uext
  /*# pemu_top.vhdl:291:54 */
  assign n1511 = n1508 + n1510;
  /*# pemu_top.vhdl:292:34 */
  assign n1513 = hits + 16'b0000000000000001;
  /*# pemu_top.vhdl:289:17 */
  assign n1514 = ev ? n1511 : code;
  /*# pemu_top.vhdl:289:17 */
  assign n1515 = ev ? n1513 : hits;
  /*# pemu_top.vhdl:298:61 */
  assign n1516 = addr[7:6]; // extract
  /*# pemu_top.vhdl:298:46 */
  assign n1519 = 2'b11 - n1516;
  /*# pemu_top.vhdl:297:21 */
  assign n1523 = prog_sel ? n2391 : 16'b0000000000000000;
  /*# pemu_top.vhdl:300:26 */
  assign n1525 = {15'b0, addr};  // uext
  /*# pemu_top.vhdl:301:25 */
  assign n1527 = n1525 == 31'b0000000000000001000000000000000;
  /*# pemu_top.vhdl:302:25 */
  assign n1529 = n1525 == 31'b0000000000000001000000000000001;
  /*# pemu_top.vhdl:303:25 */
  assign n1531 = n1525 == 31'b0000000000000001000000000000010;
  /*# pemu_top.vhdl:304:25 */
  assign n1533 = n1525 == 31'b0000000000000001000000000000011;
  /*# pemu_top.vhdl:305:77 */
  assign n1534 = pin_out[15:0]; // extract
  /*# pemu_top.vhdl:305:25 */
  assign n1536 = n1525 == 31'b0000000000000001000000000010000;
  /*# pemu_top.vhdl:306:96 */
  assign n1537 = pin_out[17:16]; // extract
  /*# pemu_top.vhdl:306:70 */
  assign n1539 = {14'b00000000000000, n1537};
  /*# pemu_top.vhdl:306:25 */
  assign n1541 = n1525 == 31'b0000000000000001000000000010001;
  /*# pemu_top.vhdl:307:77 */
  assign n1542 = pin_dir[15:0]; // extract
  /*# pemu_top.vhdl:307:25 */
  assign n1544 = n1525 == 31'b0000000000000001000000000010010;
  /*# pemu_top.vhdl:308:96 */
  assign n1545 = pin_dir[17:16]; // extract
  /*# pemu_top.vhdl:308:70 */
  assign n1547 = {14'b00000000000000, n1545};
  /*# pemu_top.vhdl:308:25 */
  assign n1549 = n1525 == 31'b0000000000000001000000000010011;
  /*# pemu_top.vhdl:309:60 */
  assign n1551 = {12'b000000000000, enable};
  /*# pemu_top.vhdl:309:25 */
  assign n1553 = n1525 == 31'b0000000000000001000000000010110;
  /*# pemu_top.vhdl:300:21 */
  assign n1554 = {n1553, n1549, n1544, n1541, n1536, n1533, n1531, n1529, n1527};
  /*# pemu_top.vhdl:300:21 */
  always @*
    case (n1554)
      9'b100000000: n1556 = n1551;
      9'b010000000: n1556 = n1547;
      9'b001000000: n1556 = n1542;
      9'b000100000: n1556 = n1539;
      9'b000010000: n1556 = n1534;
      9'b000001000: n1556 = hits;
      9'b000000100: n1556 = code;
      9'b000000010: n1556 = scratch;
      9'b000000001: n1556 = 16'b1100000100001100;
      default: n1556 = n1523;
    endcase
  /*# pemu_top.vhdl:109:13 */
  assign n1562 = addr[15:8]; // extract
  /*# pemu_top.vhdl:109:27 */
  assign n1564 = n1562 == 8'b10000001;
  /*# pemu_top.vhdl:109:40 */
  assign n1565 = addr[7]; // extract
  /*# pemu_top.vhdl:109:44 */
  assign n1566 = ~n1565;
  /*# pemu_top.vhdl:109:35 */
  assign n1567 = n1566 & n1564;
  /*# pemu_top.vhdl:110:32 */
  assign n1568 = addr[6:5]; // extract
  /*# pemu_top.vhdl:110:20 */
  assign n1569 = {29'b0, n1568};  // uext
  /*# pemu_top.vhdl:110:13 */
  assign n1570 = {1'b0, n1569};  // uext
  /*# pemu_top.vhdl:109:9 */
  assign n1573 = n1567 ? 1'b0 : 1'b1;
  /*# pemu_top.vhdl:109:9 */
  assign n1579 = n1567 ? n1570 : 32'bX;
  /*# pemu_top.vhdl:112:9 */
  assign n1585 = n1573 ? 32'b11111111111111111111111111111111 : n1579;
  /*# pemu_top.vhdl:313:26 */
  assign n1587 = $signed(n1585) >= $signed(32'b00000000000000000000000000000000);
  /*# pemu_top.vhdl:314:45 */
  assign n1588 = addr[4:0]; // extract
  /*# pemu_top.vhdl:314:30 */
  assign n1589 = {26'b0, n1588};  // uext
  /*# pemu_top.vhdl:316:68 */
  assign n1590 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:316:68 */
  assign n1592 = 2'b11 - n1590;
  /*# pemu_top.vhdl:316:72 */
  assign n1596 = {n2392, 9'b000000000};
  /*# pemu_top.vhdl:316:95 */
  assign n1597 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:316:86 */
  assign n1600 = {n1596, n2393};
  /*# pemu_top.vhdl:315:29 */
  assign n1602 = n1589 == 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:318:72 */
  assign n1603 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:318:72 */
  assign n1605 = 2'b11 - n1603;
  /*# pemu_top.vhdl:319:41 */
  assign n1608 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:319:41 */
  assign n1610 = 2'b11 - n1608;
  /*# pemu_top.vhdl:319:72 */
  assign n1612 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:319:72 */
  assign n1614 = 2'b11 - n1612;
  /*# pemu_top.vhdl:317:29 */
  assign n1619 = n1589 == 31'b0000000000000000000000000001010;
  /*# pemu_top.vhdl:320:59 */
  assign n1620 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:320:59 */
  assign n1622 = 2'b11 - n1620;
  /*# pemu_top.vhdl:320:29 */
  assign n1626 = n1589 == 31'b0000000000000000000000000001011;
  /*# pemu_top.vhdl:322:68 */
  assign n1627 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:322:68 */
  assign n1629 = 2'b11 - n1627;
  /*# pemu_top.vhdl:322:72 */
  assign n1633 = {n2419, 1'b0};
  /*# pemu_top.vhdl:322:86 */
  assign n1634 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:322:78 */
  assign n1637 = {n1633, n2420};
  /*# pemu_top.vhdl:323:42 */
  assign n1639 = {n1637, 1'b0};
  /*# pemu_top.vhdl:323:74 */
  assign n1640 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:323:74 */
  assign n1642 = 2'b11 - n1640;
  /*# pemu_top.vhdl:323:48 */
  assign n1645 = {n1639, n2421};
  /*# pemu_top.vhdl:323:78 */
  assign n1647 = {n1645, 1'b0};
  /*# pemu_top.vhdl:324:68 */
  assign n1648 = n1585[1:0];  // trunc
  /*# pemu_top.vhdl:324:68 */
  assign n1650 = 2'b11 - n1648;
  /*# pemu_top.vhdl:324:42 */
  assign n1653 = {n1647, n2422};
  /*# pemu_top.vhdl:321:29 */
  assign n1655 = n1589 == 31'b0000000000000000000000000001100;
  /*# pemu_top.vhdl:314:25 */
  assign n1656 = {n1655, n1626, n1619, n1602};
  /*# pemu_top.vhdl:314:25 */
  always @*
    case (n1656)
      4'b1000: n1657 = n1653;
      4'b0100: n1657 = n2418;
      4'b0010: n1657 = n2395;
      4'b0001: n1657 = n1600;
      default: n1657 = n1556;
    endcase
  /*# pemu_top.vhdl:314:25 */
  always @*
    case (n1656)
      4'b1000: n1658 = rx_hold;
      4'b0100: n1658 = rx_hold;
      4'b0010: n1658 = n2417;
      4'b0001: n1658 = rx_hold;
      default: n1658 = rx_hold;
    endcase
  /*# pemu_top.vhdl:313:21 */
  assign n1659 = n1587 ? n1657 : n1556;
  /*# pemu_top.vhdl:295:17 */
  assign n1660 = n1662 ? n1658 : rx_hold;
  /*# pemu_top.vhdl:295:17 */
  assign n1661 = re ? n1659 : reg_dat;
  /*# pemu_top.vhdl:295:17 */
  assign n1662 = n1587 & re;
  /*# pemu_top.vhdl:197:13 */
  assign n1664 = n327 ? reg_dat : n1661;
  /*# pemu_top.vhdl:197:13 */
  assign n1666 = n327 ? 16'b0000000000000000 : n623;
  /*# pemu_top.vhdl:197:13 */
  assign n1668 = n327 ? 32'b00000000000000000000000000000000 : n640;
  /*# pemu_top.vhdl:197:13 */
  assign n1670 = n327 ? 32'b00000000000000000000000000000000 : n641;
  /*# pemu_top.vhdl:197:13 */
  assign n1672 = n327 ? 18'b000000000000000000 : n626;
  /*# pemu_top.vhdl:66:30 */
  assign n1674 = pin_od[31:18]; // extract
  /*# pemu_top.vhdl:197:13 */
  assign n1675 = n327 ? 14'b00000000000000 : n1674;
  /*# pemu_top.vhdl:197:13 */
  assign n1677 = n327 ? 32'b00000000000000000000000000000000 : pad;
  /*# pemu_top.vhdl:197:13 */
  assign n1679 = n327 ? 32'b00000000000000000000000000000000 : s1;
  /*# pemu_top.vhdl:197:13 */
  assign n1681 = n327 ? 32'b00000000000000000000000000000000 : s2;
  /*# pemu_top.vhdl:197:13 */
  assign n1683 = n327 ? 48'b000000000000000000000000000000000000000000000000 : n329;
  /*# pemu_top.vhdl:197:13 */
  assign n1685 = n327 ? 8'b00000000 : n405;
  /*# pemu_top.vhdl:197:13 */
  assign n1687 = n327 ? 384'b000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000000000000000000000000000000000001000001000000000000111110110000010000010000000000000000000000000 : n619;
  /*# pemu_top.vhdl:197:13 */
  assign n1689 = n327 ? 4'b0000 : n628;
  /*# pemu_top.vhdl:197:13 */
  assign n1690 = n327 ? start_pc : n621;
  /*# pemu_top.vhdl:197:13 */
  assign n1691 = n327 ? tx_lo : n622;
  /*# pemu_top.vhdl:197:13 */
  assign n1692 = n327 ? rx_hold : n1660;
  /*# pemu_top.vhdl:197:13 */
  assign n1694 = n327 ? 16'b0000000000000000 : n1514;
  /*# pemu_top.vhdl:197:13 */
  assign n1696 = n327 ? 16'b0000000000000000 : n1515;
  /*# pemu_top.vhdl:197:13 */
  assign n1698 = n327 ? 1'b0 : n1484;
  /*# pemu_top.vhdl:197:13 */
  assign n1700 = n327 ? 1'b0 : n1486;
  /*# pemu_top.vhdl:197:13 */
  assign n1701 = n327 ? grp : n1488;
  /*# pemu_top.vhdl:196:9 */
  assign n1713 = {n1675, n1672};
  /*# pemu_top.vhdl:335:5 */
  tdc_line #(
    .N(192))
    u_tdc (
    .clk(clk),
    .din(n1736),
    .snap(snap));
  /*# pemu_top.vhdl:337:43 */
  assign n1736 = ui_in[3]; // extract
  /*# pemu_top.vhdl:346:22 */
  assign n1740 = rx_lvl[11:9]; // extract
  /*# pemu_top.vhdl:346:26 */
  assign n1741 = {28'b0, n1740};  // uext
  /*# pemu_top.vhdl:346:26 */
  assign n1743 = n1741 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:346:13 */
  assign n1746 = n1743 ? 1'b1 : 1'b0;
  /*# pemu_top.vhdl:346:22 */
  assign n1748 = rx_lvl[8:6]; // extract
  /*# pemu_top.vhdl:346:26 */
  assign n1749 = {28'b0, n1748};  // uext
  /*# pemu_top.vhdl:346:26 */
  assign n1751 = n1749 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:346:13 */
  assign n1753 = n1751 ? 1'b1 : n1746;
  /*# pemu_top.vhdl:346:22 */
  assign n1754 = rx_lvl[5:3]; // extract
  /*# pemu_top.vhdl:346:26 */
  assign n1755 = {28'b0, n1754};  // uext
  /*# pemu_top.vhdl:346:26 */
  assign n1757 = n1755 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:346:13 */
  assign n1759 = n1757 ? 1'b1 : n1753;
  /*# pemu_top.vhdl:346:22 */
  assign n1760 = rx_lvl[2:0]; // extract
  /*# pemu_top.vhdl:346:26 */
  assign n1761 = {28'b0, n1760};  // uext
  /*# pemu_top.vhdl:346:26 */
  assign n1763 = n1761 != 31'b0000000000000000000000000000000;
  /*# pemu_top.vhdl:346:13 */
  assign n1765 = n1763 ? 1'b1 : n1759;
  /*# pemu_top.vhdl:352:51 */
  assign n1768 = pin_out[9:4]; // extract
  /*# pemu_top.vhdl:354:38 */
  assign n1770 = pin_od[10]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1771 = n1770 ? 1'b0 : n1772;
  /*# pemu_top.vhdl:354:65 */
  assign n1772 = pin_out[10]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1773 = pin_dir[10]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1774 = pin_od[10]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1775 = ~n1774;
  /*# pemu_top.vhdl:355:77 */
  assign n1776 = pin_out[10]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1777 = ~n1776;
  /*# pemu_top.vhdl:355:63 */
  assign n1778 = n1775 | n1777;
  /*# pemu_top.vhdl:355:39 */
  assign n1779 = n1773 & n1778;
  /*# pemu_top.vhdl:354:38 */
  assign n1781 = pin_od[11]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1782 = n1781 ? 1'b0 : n1783;
  /*# pemu_top.vhdl:354:65 */
  assign n1783 = pin_out[11]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1784 = pin_dir[11]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1785 = pin_od[11]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1786 = ~n1785;
  /*# pemu_top.vhdl:355:77 */
  assign n1787 = pin_out[11]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1788 = ~n1787;
  /*# pemu_top.vhdl:355:63 */
  assign n1789 = n1786 | n1788;
  /*# pemu_top.vhdl:355:39 */
  assign n1790 = n1784 & n1789;
  /*# pemu_top.vhdl:354:38 */
  assign n1792 = pin_od[12]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1793 = n1792 ? 1'b0 : n1794;
  /*# pemu_top.vhdl:354:65 */
  assign n1794 = pin_out[12]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1795 = pin_dir[12]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1796 = pin_od[12]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1797 = ~n1796;
  /*# pemu_top.vhdl:355:77 */
  assign n1798 = pin_out[12]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1799 = ~n1798;
  /*# pemu_top.vhdl:355:63 */
  assign n1800 = n1797 | n1799;
  /*# pemu_top.vhdl:355:39 */
  assign n1801 = n1795 & n1800;
  /*# pemu_top.vhdl:354:38 */
  assign n1803 = pin_od[13]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1804 = n1803 ? 1'b0 : n1805;
  /*# pemu_top.vhdl:354:65 */
  assign n1805 = pin_out[13]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1806 = pin_dir[13]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1807 = pin_od[13]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1808 = ~n1807;
  /*# pemu_top.vhdl:355:77 */
  assign n1809 = pin_out[13]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1810 = ~n1809;
  /*# pemu_top.vhdl:355:63 */
  assign n1811 = n1808 | n1810;
  /*# pemu_top.vhdl:355:39 */
  assign n1812 = n1806 & n1811;
  /*# pemu_top.vhdl:354:38 */
  assign n1814 = pin_od[14]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1815 = n1814 ? 1'b0 : n1816;
  /*# pemu_top.vhdl:354:65 */
  assign n1816 = pin_out[14]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1817 = pin_dir[14]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1818 = pin_od[14]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1819 = ~n1818;
  /*# pemu_top.vhdl:355:77 */
  assign n1820 = pin_out[14]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1821 = ~n1820;
  /*# pemu_top.vhdl:355:63 */
  assign n1822 = n1819 | n1821;
  /*# pemu_top.vhdl:355:39 */
  assign n1823 = n1817 & n1822;
  /*# pemu_top.vhdl:354:38 */
  assign n1825 = pin_od[15]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1826 = n1825 ? 1'b0 : n1827;
  /*# pemu_top.vhdl:354:65 */
  assign n1827 = pin_out[15]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1828 = pin_dir[15]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1829 = pin_od[15]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1830 = ~n1829;
  /*# pemu_top.vhdl:355:77 */
  assign n1831 = pin_out[15]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1832 = ~n1831;
  /*# pemu_top.vhdl:355:63 */
  assign n1833 = n1830 | n1832;
  /*# pemu_top.vhdl:355:39 */
  assign n1834 = n1828 & n1833;
  /*# pemu_top.vhdl:354:38 */
  assign n1836 = pin_od[16]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1837 = n1836 ? 1'b0 : n1838;
  /*# pemu_top.vhdl:354:65 */
  assign n1838 = pin_out[16]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1839 = pin_dir[16]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1840 = pin_od[16]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1841 = ~n1840;
  /*# pemu_top.vhdl:355:77 */
  assign n1842 = pin_out[16]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1843 = ~n1842;
  /*# pemu_top.vhdl:355:63 */
  assign n1844 = n1841 | n1843;
  /*# pemu_top.vhdl:355:39 */
  assign n1845 = n1839 & n1844;
  /*# pemu_top.vhdl:354:38 */
  assign n1847 = pin_od[17]; // extract
  /*# pemu_top.vhdl:354:27 */
  assign n1848 = n1847 ? 1'b0 : n1849;
  /*# pemu_top.vhdl:354:65 */
  assign n1849 = pin_out[17]; // extract
  /*# pemu_top.vhdl:355:30 */
  assign n1850 = pin_dir[17]; // extract
  /*# pemu_top.vhdl:355:54 */
  assign n1851 = pin_od[17]; // extract
  /*# pemu_top.vhdl:355:44 */
  assign n1852 = ~n1851;
  /*# pemu_top.vhdl:355:77 */
  assign n1853 = pin_out[17]; // extract
  /*# pemu_top.vhdl:355:66 */
  assign n1854 = ~n1853;
  /*# pemu_top.vhdl:355:63 */
  assign n1855 = n1852 | n1854;
  /*# pemu_top.vhdl:355:39 */
  assign n1856 = n1850 & n1855;
  /*# pemu_top.vhdl:61:12 */
  assign n1857 = {\eng_g[0]_u_eng.pc_out , \eng_g[1]_u_eng.pc_out , \eng_g[2]_u_eng.pc_out , \eng_g[3]_u_eng.pc_out };
  /*# pemu_top.vhdl:63:12 */
  assign n1858 = {n28, n42, n56, n70};
  /*# pemu_top.vhdl:64:12 */
  assign n1859 = {n72, n58, n44, n30};
  /*# pemu_top.vhdl:76:12 */
  assign n1860 = {\eng_g[0]_u_eng.out_mask , \eng_g[1]_u_eng.out_mask , \eng_g[2]_u_eng.out_mask , \eng_g[3]_u_eng.out_mask };
  /*# pemu_top.vhdl:76:16 */
  assign n1861 = {\eng_g[0]_u_eng.out_val , \eng_g[1]_u_eng.out_val , \eng_g[2]_u_eng.out_val , \eng_g[3]_u_eng.out_val };
  /*# pemu_top.vhdl:76:20 */
  assign n1862 = {\eng_g[0]_u_eng.dir_mask , \eng_g[1]_u_eng.dir_mask , \eng_g[2]_u_eng.dir_mask , \eng_g[3]_u_eng.dir_mask };
  /*# pemu_top.vhdl:76:24 */
  assign n1863 = {\eng_g[0]_u_eng.dir_val , \eng_g[1]_u_eng.dir_val , \eng_g[2]_u_eng.dir_val , \eng_g[3]_u_eng.dir_val };
  /*# pemu_top.vhdl:78:12 */
  assign n1864 = {\eng_g[0]_u_eng.irq_set , \eng_g[1]_u_eng.irq_set , \eng_g[2]_u_eng.irq_set , \eng_g[3]_u_eng.irq_set };
  /*# pemu_top.vhdl:78:18 */
  assign n1865 = {\eng_g[0]_u_eng.irq_clr , \eng_g[1]_u_eng.irq_clr , \eng_g[2]_u_eng.irq_clr , \eng_g[3]_u_eng.irq_clr };
  /*# pemu_top.vhdl:82:12 */
  assign n1866 = {\eng_g[0]_u_eng.rx_data , \eng_g[1]_u_eng.rx_data , \eng_g[2]_u_eng.rx_data , \eng_g[3]_u_eng.rx_data };
  /*# pemu_top.vhdl:84:12 */
  assign n1867 = {\eng_g[0]_u_eng.tx_level , \eng_g[1]_u_eng.tx_level , \eng_g[2]_u_eng.tx_level , \eng_g[3]_u_eng.tx_level };
  /*# pemu_top.vhdl:84:20 */
  assign n1868 = {\eng_g[0]_u_eng.rx_level , \eng_g[1]_u_eng.rx_level , \eng_g[2]_u_eng.rx_level , \eng_g[3]_u_eng.rx_level };
  /*# pemu_top.vhdl:85:12 */
  assign n1869 = {\eng_g[0]_u_eng.pc_dbg , \eng_g[1]_u_eng.pc_dbg , \eng_g[2]_u_eng.pc_dbg , \eng_g[3]_u_eng.pc_dbg };
  /*# pemu_top.vhdl:86:12 */
  assign n1870 = {\eng_g[3]_u_eng.f_dbg , \eng_g[2]_u_eng.f_dbg , \eng_g[1]_u_eng.f_dbg , \eng_g[0]_u_eng.f_dbg };
  /*# pemu_top.vhdl:31:9 */
  assign n1871 = {n1768, n1765, miso};
  /*# pemu_top.vhdl:33:9 */
  assign n1872 = {n1848, n1837, n1826, n1815, n1804, n1793, n1782, n1771};
  /*# pemu_top.vhdl:34:9 */
  assign n1873 = {n1856, n1845, n1834, n1823, n1812, n1801, n1790, n1779};
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1874 <= n1664;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1875 <= n1666;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1876 <= n1668;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1877 <= n1670;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1878 <= n1713;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1879 <= n1677;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1880 <= n1679;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1881 <= n1681;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1882 <= n1683;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1883 <= n1685;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1884 <= n1687;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1885 <= n1689;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1886 <= n1690;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1887 <= n1691;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1888 <= n1692;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1889 <= n1694;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1890 <= n1696;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1891 <= n1698;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1892 <= n1700;
  /*# pemu_top.vhdl:196:9 */
  always @(posedge clk)
    n1893 <= n1701;
  /*# pemu_top.vhdl:168:48 */
  assign n1894 = tx_lo[n237 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:179:17 */
  assign n1895 = n279[1]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1896 = ~n1895;
  /*# pemu_top.vhdl:179:17 */
  assign n1897 = n279[0]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1898 = ~n1897;
  /*# pemu_top.vhdl:179:17 */
  assign n1899 = n1896 & n1898;
  /*# pemu_top.vhdl:179:17 */
  assign n1900 = n1896 & n1897;
  /*# pemu_top.vhdl:179:17 */
  assign n1901 = n1895 & n1898;
  /*# pemu_top.vhdl:179:17 */
  assign n1902 = n1895 & n1897;
  /*# pemu_top.vhdl:179:17 */
  assign n1903 = n281[0]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1904 = n1899 ? 1'b1 : n1903;
  /*# pemu_top.vhdl:179:17 */
  assign n1905 = n281[1]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1906 = n1900 ? 1'b1 : n1905;
  /*# pemu_top.vhdl:179:17 */
  assign n1907 = n281[2]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1908 = n1901 ? 1'b1 : n1907;
  /*# pemu_top.vhdl:179:17 */
  assign n1909 = n281[3]; // extract
  /*# pemu_top.vhdl:179:17 */
  assign n1910 = n1902 ? 1'b1 : n1909;
  /*# pemu_top.vhdl:179:17 */
  assign n1911 = {n1910, n1908, n1906, n1904};
  /*# pemu_top.vhdl:182:17 */
  assign n1912 = n291[1]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1913 = ~n1912;
  /*# pemu_top.vhdl:182:17 */
  assign n1914 = n291[0]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1915 = ~n1914;
  /*# pemu_top.vhdl:182:17 */
  assign n1916 = n1913 & n1915;
  /*# pemu_top.vhdl:182:17 */
  assign n1917 = n1913 & n1914;
  /*# pemu_top.vhdl:182:17 */
  assign n1918 = n1912 & n1915;
  /*# pemu_top.vhdl:182:17 */
  assign n1919 = n1912 & n1914;
  /*# pemu_top.vhdl:182:17 */
  assign n1920 = n293[0]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1921 = n1916 ? 1'b1 : n1920;
  /*# pemu_top.vhdl:182:17 */
  assign n1922 = n293[1]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1923 = n1917 ? 1'b1 : n1922;
  /*# pemu_top.vhdl:182:17 */
  assign n1924 = n293[2]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1925 = n1918 ? 1'b1 : n1924;
  /*# pemu_top.vhdl:182:17 */
  assign n1926 = n293[3]; // extract
  /*# pemu_top.vhdl:182:17 */
  assign n1927 = n1919 ? 1'b1 : n1926;
  /*# pemu_top.vhdl:182:17 */
  assign n1928 = {n1927, n1925, n1923, n1921};
  /*# pemu_top.vhdl:185:17 */
  assign n1929 = n303[1]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1930 = ~n1929;
  /*# pemu_top.vhdl:185:17 */
  assign n1931 = n303[0]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1932 = ~n1931;
  /*# pemu_top.vhdl:185:17 */
  assign n1933 = n1930 & n1932;
  /*# pemu_top.vhdl:185:17 */
  assign n1934 = n1930 & n1931;
  /*# pemu_top.vhdl:185:17 */
  assign n1935 = n1929 & n1932;
  /*# pemu_top.vhdl:185:17 */
  assign n1936 = n1929 & n1931;
  /*# pemu_top.vhdl:185:17 */
  assign n1937 = n306[0]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1938 = n1933 ? n305 : n1937;
  /*# pemu_top.vhdl:185:17 */
  assign n1939 = n306[1]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1940 = n1934 ? n305 : n1939;
  /*# pemu_top.vhdl:185:17 */
  assign n1941 = n306[2]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1942 = n1935 ? n305 : n1941;
  /*# pemu_top.vhdl:185:17 */
  assign n1943 = n306[3]; // extract
  /*# pemu_top.vhdl:185:17 */
  assign n1944 = n1936 ? n305 : n1943;
  /*# pemu_top.vhdl:185:17 */
  assign n1945 = {n1944, n1942, n1940, n1938};
  /*# pemu_top.vhdl:243:33 */
  assign n1946 = n475[1]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1947 = ~n1946;
  /*# pemu_top.vhdl:243:33 */
  assign n1948 = n475[0]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1949 = ~n1948;
  /*# pemu_top.vhdl:243:33 */
  assign n1950 = n1947 & n1949;
  /*# pemu_top.vhdl:243:33 */
  assign n1951 = n1947 & n1948;
  /*# pemu_top.vhdl:243:33 */
  assign n1952 = n1946 & n1949;
  /*# pemu_top.vhdl:243:33 */
  assign n1953 = n1946 & n1948;
  /*# pemu_top.vhdl:243:33 */
  assign n1954 = n433[0]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1955 = n1950 ? n477 : n1954;
  /*# pemu_top.vhdl:243:33 */
  assign n1956 = n433[1]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1957 = n1951 ? n477 : n1956;
  /*# pemu_top.vhdl:243:33 */
  assign n1958 = n433[2]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1959 = n1952 ? n477 : n1958;
  /*# pemu_top.vhdl:243:33 */
  assign n1960 = n433[3]; // extract
  /*# pemu_top.vhdl:243:33 */
  assign n1961 = n1953 ? n477 : n1960;
  /*# pemu_top.vhdl:243:33 */
  assign n1962 = {n1961, n1959, n1957, n1955};
  /*# pemu_top.vhdl:244:33 */
  assign n1963 = n481[1]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1964 = ~n1963;
  /*# pemu_top.vhdl:244:33 */
  assign n1965 = n481[0]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1966 = ~n1965;
  /*# pemu_top.vhdl:244:33 */
  assign n1967 = n1964 & n1966;
  /*# pemu_top.vhdl:244:33 */
  assign n1968 = n1964 & n1965;
  /*# pemu_top.vhdl:244:33 */
  assign n1969 = n1963 & n1966;
  /*# pemu_top.vhdl:244:33 */
  assign n1970 = n1963 & n1965;
  /*# pemu_top.vhdl:244:33 */
  assign n1971 = start_pc[5:0]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1972 = n1967 ? n483 : n1971;
  /*# pemu_top.vhdl:244:33 */
  assign n1973 = start_pc[11:6]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1974 = n1968 ? n483 : n1973;
  /*# pemu_top.vhdl:244:33 */
  assign n1975 = start_pc[17:12]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1976 = n1969 ? n483 : n1975;
  /*# pemu_top.vhdl:244:33 */
  assign n1977 = start_pc[23:18]; // extract
  /*# pemu_top.vhdl:244:33 */
  assign n1978 = n1970 ? n483 : n1977;
  /*# pemu_top.vhdl:244:33 */
  assign n1979 = {n1978, n1976, n1974, n1972};
  /*# pemu_top.vhdl:246:33 */
  assign n1980 = n489[1]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1981 = ~n1980;
  /*# pemu_top.vhdl:246:33 */
  assign n1982 = n489[0]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1983 = ~n1982;
  /*# pemu_top.vhdl:246:33 */
  assign n1984 = n1981 & n1983;
  /*# pemu_top.vhdl:246:33 */
  assign n1985 = n1981 & n1982;
  /*# pemu_top.vhdl:246:33 */
  assign n1986 = n1980 & n1983;
  /*# pemu_top.vhdl:246:33 */
  assign n1987 = n1980 & n1982;
  /*# pemu_top.vhdl:246:33 */
  assign n1988 = cfg[4:0]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1989 = n1984 ? n491 : n1988;
  /*# pemu_top.vhdl:246:33 */
  assign n1990 = cfg[95:5]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1991 = cfg[100:96]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1992 = n1985 ? n491 : n1991;
  /*# pemu_top.vhdl:246:33 */
  assign n1993 = cfg[191:101]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1994 = cfg[196:192]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1995 = n1986 ? n491 : n1994;
  /*# pemu_top.vhdl:246:33 */
  assign n1996 = cfg[287:197]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1997 = cfg[292:288]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n1998 = n1987 ? n491 : n1997;
  /*# pemu_top.vhdl:246:33 */
  assign n1999 = cfg[383:293]; // extract
  /*# pemu_top.vhdl:246:33 */
  assign n2000 = {n1999, n1998, n1996, n1995, n1993, n1992, n1990, n1989};
  /*# pemu_top.vhdl:247:33 */
  assign n2001 = n495[1]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2002 = ~n2001;
  /*# pemu_top.vhdl:247:33 */
  assign n2003 = n495[0]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2004 = ~n2003;
  /*# pemu_top.vhdl:247:33 */
  assign n2005 = n2002 & n2004;
  /*# pemu_top.vhdl:247:33 */
  assign n2006 = n2002 & n2003;
  /*# pemu_top.vhdl:247:33 */
  assign n2007 = n2001 & n2004;
  /*# pemu_top.vhdl:247:33 */
  assign n2008 = n2001 & n2003;
  /*# pemu_top.vhdl:247:33 */
  assign n2009 = n2000[4:0]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2010 = n2000[9:5]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2011 = n2005 ? n497 : n2010;
  /*# pemu_top.vhdl:247:33 */
  assign n2012 = n2000[100:10]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2013 = n2000[105:101]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2014 = n2006 ? n497 : n2013;
  /*# pemu_top.vhdl:247:33 */
  assign n2015 = n2000[196:106]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2016 = n2000[201:197]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2017 = n2007 ? n497 : n2016;
  /*# pemu_top.vhdl:247:33 */
  assign n2018 = n2000[292:202]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2019 = n2000[297:293]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2020 = n2008 ? n497 : n2019;
  /*# pemu_top.vhdl:247:33 */
  assign n2021 = n2000[383:298]; // extract
  /*# pemu_top.vhdl:247:33 */
  assign n2022 = {n2021, n2020, n2018, n2017, n2015, n2014, n2012, n2011, n2009};
  /*# pemu_top.vhdl:248:33 */
  assign n2023 = n501[1]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2024 = ~n2023;
  /*# pemu_top.vhdl:248:33 */
  assign n2025 = n501[0]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2026 = ~n2025;
  /*# pemu_top.vhdl:248:33 */
  assign n2027 = n2024 & n2026;
  /*# pemu_top.vhdl:248:33 */
  assign n2028 = n2024 & n2025;
  /*# pemu_top.vhdl:248:33 */
  assign n2029 = n2023 & n2026;
  /*# pemu_top.vhdl:248:33 */
  assign n2030 = n2023 & n2025;
  /*# pemu_top.vhdl:248:33 */
  assign n2031 = n2022[24:0]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2032 = n2022[30:25]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2033 = n2027 ? n503 : n2032;
  /*# pemu_top.vhdl:248:33 */
  assign n2034 = n2022[120:31]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2035 = n2022[126:121]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2036 = n2028 ? n503 : n2035;
  /*# pemu_top.vhdl:248:33 */
  assign n2037 = n2022[216:127]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2038 = n2022[222:217]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2039 = n2029 ? n503 : n2038;
  /*# pemu_top.vhdl:248:33 */
  assign n2040 = n2022[312:223]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2041 = n2022[318:313]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2042 = n2030 ? n503 : n2041;
  /*# pemu_top.vhdl:248:33 */
  assign n2043 = n2022[383:319]; // extract
  /*# pemu_top.vhdl:248:33 */
  assign n2044 = {n2043, n2042, n2040, n2039, n2037, n2036, n2034, n2033, n2031};
  /*# pemu_top.vhdl:250:33 */
  assign n2045 = n509[1]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2046 = ~n2045;
  /*# pemu_top.vhdl:250:33 */
  assign n2047 = n509[0]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2048 = ~n2047;
  /*# pemu_top.vhdl:250:33 */
  assign n2049 = n2046 & n2048;
  /*# pemu_top.vhdl:250:33 */
  assign n2050 = n2046 & n2047;
  /*# pemu_top.vhdl:250:33 */
  assign n2051 = n2045 & n2048;
  /*# pemu_top.vhdl:250:33 */
  assign n2052 = n2045 & n2047;
  /*# pemu_top.vhdl:250:33 */
  assign n2053 = cfg[9:0]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2054 = cfg[14:10]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2055 = n2049 ? n511 : n2054;
  /*# pemu_top.vhdl:250:33 */
  assign n2056 = cfg[105:15]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2057 = cfg[110:106]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2058 = n2050 ? n511 : n2057;
  /*# pemu_top.vhdl:250:33 */
  assign n2059 = cfg[201:111]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2060 = cfg[206:202]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2061 = n2051 ? n511 : n2060;
  /*# pemu_top.vhdl:250:33 */
  assign n2062 = cfg[297:207]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2063 = cfg[302:298]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2064 = n2052 ? n511 : n2063;
  /*# pemu_top.vhdl:250:33 */
  assign n2065 = cfg[383:303]; // extract
  /*# pemu_top.vhdl:250:33 */
  assign n2066 = {n2065, n2064, n2062, n2061, n2059, n2058, n2056, n2055, n2053};
  /*# pemu_top.vhdl:251:33 */
  assign n2067 = n515[1]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2068 = ~n2067;
  /*# pemu_top.vhdl:251:33 */
  assign n2069 = n515[0]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2070 = ~n2069;
  /*# pemu_top.vhdl:251:33 */
  assign n2071 = n2068 & n2070;
  /*# pemu_top.vhdl:251:33 */
  assign n2072 = n2068 & n2069;
  /*# pemu_top.vhdl:251:33 */
  assign n2073 = n2067 & n2070;
  /*# pemu_top.vhdl:251:33 */
  assign n2074 = n2067 & n2069;
  /*# pemu_top.vhdl:251:33 */
  assign n2075 = n2066[30:0]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2076 = n2066[33:31]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2077 = n2071 ? n517 : n2076;
  /*# pemu_top.vhdl:251:33 */
  assign n2078 = n2066[126:34]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2079 = n2066[129:127]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2080 = n2072 ? n517 : n2079;
  /*# pemu_top.vhdl:251:33 */
  assign n2081 = n2066[222:130]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2082 = n2066[225:223]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2083 = n2073 ? n517 : n2082;
  /*# pemu_top.vhdl:251:33 */
  assign n2084 = n2066[318:226]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2085 = n2066[321:319]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2086 = n2074 ? n517 : n2085;
  /*# pemu_top.vhdl:251:33 */
  assign n2087 = n2066[383:322]; // extract
  /*# pemu_top.vhdl:251:33 */
  assign n2088 = {n2087, n2086, n2084, n2083, n2081, n2080, n2078, n2077, n2075};
  /*# pemu_top.vhdl:252:33 */
  assign n2089 = n521[1]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2090 = ~n2089;
  /*# pemu_top.vhdl:252:33 */
  assign n2091 = n521[0]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2092 = ~n2091;
  /*# pemu_top.vhdl:252:33 */
  assign n2093 = n2090 & n2092;
  /*# pemu_top.vhdl:252:33 */
  assign n2094 = n2090 & n2091;
  /*# pemu_top.vhdl:252:33 */
  assign n2095 = n2089 & n2092;
  /*# pemu_top.vhdl:252:33 */
  assign n2096 = n2089 & n2091;
  /*# pemu_top.vhdl:252:33 */
  assign n2097 = n2088[14:0]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2098 = n2088[19:15]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2099 = n2093 ? n523 : n2098;
  /*# pemu_top.vhdl:252:33 */
  assign n2100 = n2088[110:20]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2101 = n2088[115:111]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2102 = n2094 ? n523 : n2101;
  /*# pemu_top.vhdl:252:33 */
  assign n2103 = n2088[206:116]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2104 = n2088[211:207]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2105 = n2095 ? n523 : n2104;
  /*# pemu_top.vhdl:252:33 */
  assign n2106 = n2088[302:212]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2107 = n2088[307:303]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2108 = n2096 ? n523 : n2107;
  /*# pemu_top.vhdl:252:33 */
  assign n2109 = n2088[383:308]; // extract
  /*# pemu_top.vhdl:252:33 */
  assign n2110 = {n2109, n2108, n2106, n2105, n2103, n2102, n2100, n2099, n2097};
  /*# pemu_top.vhdl:253:33 */
  assign n2111 = n527[1]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2112 = ~n2111;
  /*# pemu_top.vhdl:253:33 */
  assign n2113 = n527[0]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2114 = ~n2113;
  /*# pemu_top.vhdl:253:33 */
  assign n2115 = n2112 & n2114;
  /*# pemu_top.vhdl:253:33 */
  assign n2116 = n2112 & n2113;
  /*# pemu_top.vhdl:253:33 */
  assign n2117 = n2111 & n2114;
  /*# pemu_top.vhdl:253:33 */
  assign n2118 = n2111 & n2113;
  /*# pemu_top.vhdl:253:33 */
  assign n2119 = n2110[33:0]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2120 = n2110[35:34]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2121 = n2115 ? n529 : n2120;
  /*# pemu_top.vhdl:253:33 */
  assign n2122 = n2110[129:36]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2123 = n2110[131:130]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2124 = n2116 ? n529 : n2123;
  /*# pemu_top.vhdl:253:33 */
  assign n2125 = n2110[225:132]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2126 = n2110[227:226]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2127 = n2117 ? n529 : n2126;
  /*# pemu_top.vhdl:253:33 */
  assign n2128 = n2110[321:228]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2129 = n2110[323:322]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2130 = n2118 ? n529 : n2129;
  /*# pemu_top.vhdl:253:33 */
  assign n2131 = n2110[383:324]; // extract
  /*# pemu_top.vhdl:253:33 */
  assign n2132 = {n2131, n2130, n2128, n2127, n2125, n2124, n2122, n2121, n2119};
  /*# pemu_top.vhdl:255:33 */
  assign n2133 = n535[1]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2134 = ~n2133;
  /*# pemu_top.vhdl:255:33 */
  assign n2135 = n535[0]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2136 = ~n2135;
  /*# pemu_top.vhdl:255:33 */
  assign n2137 = n2134 & n2136;
  /*# pemu_top.vhdl:255:33 */
  assign n2138 = n2134 & n2135;
  /*# pemu_top.vhdl:255:33 */
  assign n2139 = n2133 & n2136;
  /*# pemu_top.vhdl:255:33 */
  assign n2140 = n2133 & n2135;
  /*# pemu_top.vhdl:255:33 */
  assign n2141 = cfg[35:0]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2142 = cfg[36]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2143 = n2137 ? n537 : n2142;
  /*# pemu_top.vhdl:255:33 */
  assign n2144 = cfg[131:37]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2145 = cfg[132]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2146 = n2138 ? n537 : n2145;
  /*# pemu_top.vhdl:255:33 */
  assign n2147 = cfg[227:133]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2148 = cfg[228]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2149 = n2139 ? n537 : n2148;
  /*# pemu_top.vhdl:255:33 */
  assign n2150 = cfg[323:229]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2151 = cfg[324]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2152 = n2140 ? n537 : n2151;
  /*# pemu_top.vhdl:255:33 */
  assign n2153 = cfg[383:325]; // extract
  /*# pemu_top.vhdl:255:33 */
  assign n2154 = {n2153, n2152, n2150, n2149, n2147, n2146, n2144, n2143, n2141};
  /*# pemu_top.vhdl:256:33 */
  assign n2155 = n541[1]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2156 = ~n2155;
  /*# pemu_top.vhdl:256:33 */
  assign n2157 = n541[0]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2158 = ~n2157;
  /*# pemu_top.vhdl:256:33 */
  assign n2159 = n2156 & n2158;
  /*# pemu_top.vhdl:256:33 */
  assign n2160 = n2156 & n2157;
  /*# pemu_top.vhdl:256:33 */
  assign n2161 = n2155 & n2158;
  /*# pemu_top.vhdl:256:33 */
  assign n2162 = n2155 & n2157;
  /*# pemu_top.vhdl:256:33 */
  assign n2163 = n2154[36:0]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2164 = n2154[37]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2165 = n2159 ? n543 : n2164;
  /*# pemu_top.vhdl:256:33 */
  assign n2166 = n2154[132:38]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2167 = n2154[133]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2168 = n2160 ? n543 : n2167;
  /*# pemu_top.vhdl:256:33 */
  assign n2169 = n2154[228:134]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2170 = n2154[229]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2171 = n2161 ? n543 : n2170;
  /*# pemu_top.vhdl:256:33 */
  assign n2172 = n2154[324:230]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2173 = n2154[325]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2174 = n2162 ? n543 : n2173;
  /*# pemu_top.vhdl:256:33 */
  assign n2175 = n2154[383:326]; // extract
  /*# pemu_top.vhdl:256:33 */
  assign n2176 = {n2175, n2174, n2172, n2171, n2169, n2168, n2166, n2165, n2163};
  /*# pemu_top.vhdl:257:33 */
  assign n2177 = n547[1]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2178 = ~n2177;
  /*# pemu_top.vhdl:257:33 */
  assign n2179 = n547[0]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2180 = ~n2179;
  /*# pemu_top.vhdl:257:33 */
  assign n2181 = n2178 & n2180;
  /*# pemu_top.vhdl:257:33 */
  assign n2182 = n2178 & n2179;
  /*# pemu_top.vhdl:257:33 */
  assign n2183 = n2177 & n2180;
  /*# pemu_top.vhdl:257:33 */
  assign n2184 = n2177 & n2179;
  /*# pemu_top.vhdl:257:33 */
  assign n2185 = n2176[37:0]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2186 = n2176[38]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2187 = n2181 ? n549 : n2186;
  /*# pemu_top.vhdl:257:33 */
  assign n2188 = n2176[133:39]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2189 = n2176[134]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2190 = n2182 ? n549 : n2189;
  /*# pemu_top.vhdl:257:33 */
  assign n2191 = n2176[229:135]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2192 = n2176[230]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2193 = n2183 ? n549 : n2192;
  /*# pemu_top.vhdl:257:33 */
  assign n2194 = n2176[325:231]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2195 = n2176[326]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2196 = n2184 ? n549 : n2195;
  /*# pemu_top.vhdl:257:33 */
  assign n2197 = n2176[383:327]; // extract
  /*# pemu_top.vhdl:257:33 */
  assign n2198 = {n2197, n2196, n2194, n2193, n2191, n2190, n2188, n2187, n2185};
  /*# pemu_top.vhdl:258:33 */
  assign n2199 = n553[1]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2200 = ~n2199;
  /*# pemu_top.vhdl:258:33 */
  assign n2201 = n553[0]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2202 = ~n2201;
  /*# pemu_top.vhdl:258:33 */
  assign n2203 = n2200 & n2202;
  /*# pemu_top.vhdl:258:33 */
  assign n2204 = n2200 & n2201;
  /*# pemu_top.vhdl:258:33 */
  assign n2205 = n2199 & n2202;
  /*# pemu_top.vhdl:258:33 */
  assign n2206 = n2199 & n2201;
  /*# pemu_top.vhdl:258:33 */
  assign n2207 = n2198[38:0]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2208 = n2198[39]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2209 = n2203 ? n555 : n2208;
  /*# pemu_top.vhdl:258:33 */
  assign n2210 = n2198[134:40]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2211 = n2198[135]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2212 = n2204 ? n555 : n2211;
  /*# pemu_top.vhdl:258:33 */
  assign n2213 = n2198[230:136]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2214 = n2198[231]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2215 = n2205 ? n555 : n2214;
  /*# pemu_top.vhdl:258:33 */
  assign n2216 = n2198[326:232]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2217 = n2198[327]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2218 = n2206 ? n555 : n2217;
  /*# pemu_top.vhdl:258:33 */
  assign n2219 = n2198[383:328]; // extract
  /*# pemu_top.vhdl:258:33 */
  assign n2220 = {n2219, n2218, n2216, n2215, n2213, n2212, n2210, n2209, n2207};
  /*# pemu_top.vhdl:259:33 */
  assign n2221 = n559[1]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2222 = ~n2221;
  /*# pemu_top.vhdl:259:33 */
  assign n2223 = n559[0]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2224 = ~n2223;
  /*# pemu_top.vhdl:259:33 */
  assign n2225 = n2222 & n2224;
  /*# pemu_top.vhdl:259:33 */
  assign n2226 = n2222 & n2223;
  /*# pemu_top.vhdl:259:33 */
  assign n2227 = n2221 & n2224;
  /*# pemu_top.vhdl:259:33 */
  assign n2228 = n2221 & n2223;
  /*# pemu_top.vhdl:259:33 */
  assign n2229 = n2220[19:0]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2230 = n2220[24:20]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2231 = n2225 ? n561 : n2230;
  /*# pemu_top.vhdl:259:33 */
  assign n2232 = n2220[115:25]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2233 = n2220[120:116]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2234 = n2226 ? n561 : n2233;
  /*# pemu_top.vhdl:259:33 */
  assign n2235 = n2220[211:121]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2236 = n2220[216:212]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2237 = n2227 ? n561 : n2236;
  /*# pemu_top.vhdl:259:33 */
  assign n2238 = n2220[307:217]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2239 = n2220[312:308]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2240 = n2228 ? n561 : n2239;
  /*# pemu_top.vhdl:259:33 */
  assign n2241 = n2220[383:313]; // extract
  /*# pemu_top.vhdl:259:33 */
  assign n2242 = {n2241, n2240, n2238, n2237, n2235, n2234, n2232, n2231, n2229};
  /*# pemu_top.vhdl:261:33 */
  assign n2243 = n567[1]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2244 = ~n2243;
  /*# pemu_top.vhdl:261:33 */
  assign n2245 = n567[0]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2246 = ~n2245;
  /*# pemu_top.vhdl:261:33 */
  assign n2247 = n2244 & n2246;
  /*# pemu_top.vhdl:261:33 */
  assign n2248 = n2244 & n2245;
  /*# pemu_top.vhdl:261:33 */
  assign n2249 = n2243 & n2246;
  /*# pemu_top.vhdl:261:33 */
  assign n2250 = n2243 & n2245;
  /*# pemu_top.vhdl:261:33 */
  assign n2251 = cfg[45:0]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2252 = cfg[51:46]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2253 = n2247 ? n569 : n2252;
  /*# pemu_top.vhdl:261:33 */
  assign n2254 = cfg[141:52]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2255 = cfg[147:142]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2256 = n2248 ? n569 : n2255;
  /*# pemu_top.vhdl:261:33 */
  assign n2257 = cfg[237:148]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2258 = cfg[243:238]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2259 = n2249 ? n569 : n2258;
  /*# pemu_top.vhdl:261:33 */
  assign n2260 = cfg[333:244]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2261 = cfg[339:334]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2262 = n2250 ? n569 : n2261;
  /*# pemu_top.vhdl:261:33 */
  assign n2263 = cfg[383:340]; // extract
  /*# pemu_top.vhdl:261:33 */
  assign n2264 = {n2263, n2262, n2260, n2259, n2257, n2256, n2254, n2253, n2251};
  /*# pemu_top.vhdl:262:33 */
  assign n2265 = n573[1]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2266 = ~n2265;
  /*# pemu_top.vhdl:262:33 */
  assign n2267 = n573[0]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2268 = ~n2267;
  /*# pemu_top.vhdl:262:33 */
  assign n2269 = n2266 & n2268;
  /*# pemu_top.vhdl:262:33 */
  assign n2270 = n2266 & n2267;
  /*# pemu_top.vhdl:262:33 */
  assign n2271 = n2265 & n2268;
  /*# pemu_top.vhdl:262:33 */
  assign n2272 = n2265 & n2267;
  /*# pemu_top.vhdl:262:33 */
  assign n2273 = n2264[39:0]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2274 = n2264[45:40]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2275 = n2269 ? n575 : n2274;
  /*# pemu_top.vhdl:262:33 */
  assign n2276 = n2264[135:46]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2277 = n2264[141:136]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2278 = n2270 ? n575 : n2277;
  /*# pemu_top.vhdl:262:33 */
  assign n2279 = n2264[231:142]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2280 = n2264[237:232]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2281 = n2271 ? n575 : n2280;
  /*# pemu_top.vhdl:262:33 */
  assign n2282 = n2264[327:238]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2283 = n2264[333:328]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2284 = n2272 ? n575 : n2283;
  /*# pemu_top.vhdl:262:33 */
  assign n2285 = n2264[383:334]; // extract
  /*# pemu_top.vhdl:262:33 */
  assign n2286 = {n2285, n2284, n2282, n2281, n2279, n2278, n2276, n2275, n2273};
  /*# pemu_top.vhdl:264:33 */
  assign n2287 = n581[1]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2288 = ~n2287;
  /*# pemu_top.vhdl:264:33 */
  assign n2289 = n581[0]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2290 = ~n2289;
  /*# pemu_top.vhdl:264:33 */
  assign n2291 = n2288 & n2290;
  /*# pemu_top.vhdl:264:33 */
  assign n2292 = n2288 & n2289;
  /*# pemu_top.vhdl:264:33 */
  assign n2293 = n2287 & n2290;
  /*# pemu_top.vhdl:264:33 */
  assign n2294 = n2287 & n2289;
  /*# pemu_top.vhdl:264:33 */
  assign n2295 = cfg[51:0]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2296 = cfg[57:52]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2297 = n2291 ? n583 : n2296;
  /*# pemu_top.vhdl:264:33 */
  assign n2298 = cfg[147:58]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2299 = cfg[153:148]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2300 = n2292 ? n583 : n2299;
  /*# pemu_top.vhdl:264:33 */
  assign n2301 = cfg[243:154]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2302 = cfg[249:244]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2303 = n2293 ? n583 : n2302;
  /*# pemu_top.vhdl:264:33 */
  assign n2304 = cfg[339:250]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2305 = cfg[345:340]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2306 = n2294 ? n583 : n2305;
  /*# pemu_top.vhdl:264:33 */
  assign n2307 = cfg[383:346]; // extract
  /*# pemu_top.vhdl:264:33 */
  assign n2308 = {n2307, n2306, n2304, n2303, n2301, n2300, n2298, n2297, n2295};
  /*# pemu_top.vhdl:265:33 */
  assign n2309 = n587[1]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2310 = ~n2309;
  /*# pemu_top.vhdl:265:33 */
  assign n2311 = n587[0]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2312 = ~n2311;
  /*# pemu_top.vhdl:265:33 */
  assign n2313 = n2310 & n2312;
  /*# pemu_top.vhdl:265:33 */
  assign n2314 = n2310 & n2311;
  /*# pemu_top.vhdl:265:33 */
  assign n2315 = n2309 & n2312;
  /*# pemu_top.vhdl:265:33 */
  assign n2316 = n2309 & n2311;
  /*# pemu_top.vhdl:265:33 */
  assign n2317 = n2308[57:0]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2318 = n2308[63:58]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2319 = n2313 ? n589 : n2318;
  /*# pemu_top.vhdl:265:33 */
  assign n2320 = n2308[153:64]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2321 = n2308[159:154]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2322 = n2314 ? n589 : n2321;
  /*# pemu_top.vhdl:265:33 */
  assign n2323 = n2308[249:160]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2324 = n2308[255:250]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2325 = n2315 ? n589 : n2324;
  /*# pemu_top.vhdl:265:33 */
  assign n2326 = n2308[345:256]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2327 = n2308[351:346]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2328 = n2316 ? n589 : n2327;
  /*# pemu_top.vhdl:265:33 */
  assign n2329 = n2308[383:352]; // extract
  /*# pemu_top.vhdl:265:33 */
  assign n2330 = {n2329, n2328, n2326, n2325, n2323, n2322, n2320, n2319, n2317};
  /*# pemu_top.vhdl:266:39 */
  assign n2331 = n595[1]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2332 = ~n2331;
  /*# pemu_top.vhdl:266:39 */
  assign n2333 = n595[0]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2334 = ~n2333;
  /*# pemu_top.vhdl:266:39 */
  assign n2335 = n2332 & n2334;
  /*# pemu_top.vhdl:266:39 */
  assign n2336 = n2332 & n2333;
  /*# pemu_top.vhdl:266:39 */
  assign n2337 = n2331 & n2334;
  /*# pemu_top.vhdl:266:39 */
  assign n2338 = n2331 & n2333;
  /*# pemu_top.vhdl:266:39 */
  assign n2339 = cfg[63:0]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2340 = cfg[79:64]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2341 = n2335 ? wdat : n2340;
  /*# pemu_top.vhdl:266:39 */
  assign n2342 = cfg[159:80]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2343 = cfg[175:160]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2344 = n2336 ? wdat : n2343;
  /*# pemu_top.vhdl:266:39 */
  assign n2345 = cfg[255:176]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2346 = cfg[271:256]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2347 = n2337 ? wdat : n2346;
  /*# pemu_top.vhdl:266:39 */
  assign n2348 = cfg[351:272]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2349 = cfg[367:352]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2350 = n2338 ? wdat : n2349;
  /*# pemu_top.vhdl:266:39 */
  assign n2351 = cfg[383:368]; // extract
  /*# pemu_top.vhdl:266:39 */
  assign n2352 = {n2351, n2350, n2348, n2347, n2345, n2344, n2342, n2341, n2339};
  /*# pemu_top.vhdl:267:39 */
  assign n2353 = n602[1]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2354 = ~n2353;
  /*# pemu_top.vhdl:267:39 */
  assign n2355 = n602[0]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2356 = ~n2355;
  /*# pemu_top.vhdl:267:39 */
  assign n2357 = n2354 & n2356;
  /*# pemu_top.vhdl:267:39 */
  assign n2358 = n2354 & n2355;
  /*# pemu_top.vhdl:267:39 */
  assign n2359 = n2353 & n2356;
  /*# pemu_top.vhdl:267:39 */
  assign n2360 = n2353 & n2355;
  /*# pemu_top.vhdl:267:39 */
  assign n2361 = cfg[79:0]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2362 = cfg[95:80]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2363 = n2357 ? wdat : n2362;
  /*# pemu_top.vhdl:267:39 */
  assign n2364 = cfg[175:96]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2365 = cfg[191:176]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2366 = n2358 ? wdat : n2365;
  /*# pemu_top.vhdl:267:39 */
  assign n2367 = cfg[271:192]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2368 = cfg[287:272]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2369 = n2359 ? wdat : n2368;
  /*# pemu_top.vhdl:267:39 */
  assign n2370 = cfg[367:288]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2371 = cfg[383:368]; // extract
  /*# pemu_top.vhdl:267:39 */
  assign n2372 = n2360 ? wdat : n2371;
  /*# pemu_top.vhdl:267:39 */
  assign n2373 = {n2372, n2370, n2369, n2367, n2366, n2364, n2363, n2361};
  /*# pemu_top.vhdl:268:39 */
  assign n2374 = n609[1]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2375 = ~n2374;
  /*# pemu_top.vhdl:268:39 */
  assign n2376 = n609[0]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2377 = ~n2376;
  /*# pemu_top.vhdl:268:39 */
  assign n2378 = n2375 & n2377;
  /*# pemu_top.vhdl:268:39 */
  assign n2379 = n2375 & n2376;
  /*# pemu_top.vhdl:268:39 */
  assign n2380 = n2374 & n2377;
  /*# pemu_top.vhdl:268:39 */
  assign n2381 = n2374 & n2376;
  /*# pemu_top.vhdl:268:39 */
  assign n2382 = tx_lo[15:0]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2383 = n2378 ? wdat : n2382;
  /*# pemu_top.vhdl:268:39 */
  assign n2384 = tx_lo[31:16]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2385 = n2379 ? wdat : n2384;
  /*# pemu_top.vhdl:268:39 */
  assign n2386 = tx_lo[47:32]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2387 = n2380 ? wdat : n2386;
  /*# pemu_top.vhdl:268:39 */
  assign n2388 = tx_lo[63:48]; // extract
  /*# pemu_top.vhdl:268:39 */
  assign n2389 = n2381 ? wdat : n2388;
  /*# pemu_top.vhdl:268:39 */
  assign n2390 = {n2389, n2387, n2385, n2383};
  /*# pemu_top.vhdl:298:46 */
  assign n2391 = instr_arr[n1519 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:316:68 */
  assign n2392 = pc_dbg[n1592 * 6 +: 6]; //(Bmux)
  /*# pemu_top.vhdl:316:95 */
  assign n2393 = enable[n1597 * 1 +: 1]; //(Bmux)
  /*# pemu_top.vhdl:318:72 */
  assign n2394 = rx_data[n1605 * 32 +: 32]; //(Bmux)
  /*# pemu_top.vhdl:318:74 */
  assign n2395 = n2394[15:0]; // extract
  /*# pemu_top.vhdl:319:74 */
  assign n2396 = rx_data[127:16]; // extract
  /*# pemu_top.vhdl:319:72 */
  assign n2398 = {16'bX, n2396};
  /*# pemu_top.vhdl:319:72 */
  assign n2399 = n2398[n1614 * 32 +: 32]; //(Bmux)
  /*# pemu_top.vhdl:319:74 */
  assign n2400 = n2399[15:0]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2401 = n1610[1]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2402 = ~n2401;
  /*# pemu_top.vhdl:319:33 */
  assign n2403 = n1610[0]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2404 = ~n2403;
  /*# pemu_top.vhdl:319:33 */
  assign n2405 = n2402 & n2404;
  /*# pemu_top.vhdl:319:33 */
  assign n2406 = n2402 & n2403;
  /*# pemu_top.vhdl:319:33 */
  assign n2407 = n2401 & n2404;
  /*# pemu_top.vhdl:319:33 */
  assign n2408 = n2401 & n2403;
  /*# pemu_top.vhdl:319:33 */
  assign n2409 = rx_hold[15:0]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2410 = n2405 ? n2400 : n2409;
  /*# pemu_top.vhdl:319:33 */
  assign n2411 = rx_hold[31:16]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2412 = n2406 ? n2400 : n2411;
  /*# pemu_top.vhdl:319:33 */
  assign n2413 = rx_hold[47:32]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2414 = n2407 ? n2400 : n2413;
  /*# pemu_top.vhdl:319:33 */
  assign n2415 = rx_hold[63:48]; // extract
  /*# pemu_top.vhdl:319:33 */
  assign n2416 = n2408 ? n2400 : n2415;
  /*# pemu_top.vhdl:319:33 */
  assign n2417 = {n2416, n2414, n2412, n2410};
  /*# pemu_top.vhdl:320:59 */
  assign n2418 = rx_hold[n1622 * 16 +: 16]; //(Bmux)
  /*# pemu_top.vhdl:322:68 */
  assign n2419 = pc_dbg[n1629 * 6 +: 6]; //(Bmux)
  /*# pemu_top.vhdl:322:86 */
  assign n2420 = f_dbg[n1634 * 1 +: 1]; //(Bmux)
  /*# pemu_top.vhdl:323:74 */
  assign n2421 = rx_lvl[n1642 * 3 +: 3]; //(Bmux)
  /*# pemu_top.vhdl:324:68 */
  assign n2422 = tx_lvl[n1650 * 3 +: 3]; //(Bmux)
endmodule

