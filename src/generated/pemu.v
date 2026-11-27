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
  wire [95:0] n2670;
  wire [582:0] r;
  wire [582:0] rin;
  wire [5:0] n2683;
  wire [5:0] n2684;
  wire n2685;
  wire [2:0] n2686;
  wire [2:0] n2687;
  wire [31:0] n2688;
  wire n2728;
  wire [31:0] n2729;
  wire n2730;
  wire n2731;
  wire n2732;
  wire [5:0] n2733;
  wire [30:0] n2734;
  wire n2736;
  wire n2737;
  wire [4:0] n2738;
  wire n2744;
  wire n2747;
  wire n2748;
  wire n2751;
  wire n2752;
  wire n2753;
  wire n2754;
  wire n2755;
  wire [31:0] n2757;
  wire n2759;
  wire [31:0] n2760;
  wire n2762;
  wire n2763;
  wire [31:0] n2767;
  wire n2769;
  wire n2770;
  wire [31:0] n2771;
  wire [32:0] n2773;
  wire [31:0] n2774;
  wire [32:0] n2776;
  wire [32:0] n2777;
  wire n2778;
  wire [31:0] n2779;
  wire [31:0] n2780;
  wire [31:0] n2781;
  wire [7:0] n2782;
  wire [247:0] n2783;
  wire n2785;
  wire [2:0] n2788;
  wire [3:0] n2790;
  wire [3:0] n2792;
  wire [30:0] n2793;
  wire n2795;
  wire [3:0] n2796;
  wire [3:0] n2798;
  wire [1:0] n2799;
  wire [2:0] n2801;
  wire n2802;
  wire [31:0] n2803;
  wire [31:0] n2805;
  wire [2:0] n2806;
  wire [2:0] n2807;
  wire [30:0] n2808;
  wire [3:0] n2810;
  wire [3:0] n2811;
  wire [31:0] n2812;
  wire [31:0] n2814;
  wire [30:0] n2815;
  wire [3:0] n2816;
  wire [31:0] n2817;
  wire n2819;
  wire n2820;
  wire [31:0] n2821;
  wire n2823;
  wire n2824;
  wire [1:0] n2825;
  wire [1:0] n2829;
  wire n2834;
  wire [3:0] n2835;
  wire [1:0] n2836;
  wire [30:0] n2837;
  wire n2839;
  wire n2840;
  wire [4:0] n2842;
  wire [1:0] n2843;
  wire [30:0] n2844;
  wire [31:0] n2845;
  wire [31:0] n2856;
  wire n2858;
  wire [31:0] n2859;
  wire n2861;
  wire [31:0] n2863;
  wire [31:0] n2865;
  wire [31:0] n2867;
  wire [31:0] n2869;
  wire [30:0] n2871;
  wire [31:0] n2880;
  wire n2882;
  wire [31:0] n2883;
  wire n2885;
  wire [31:0] n2887;
  wire [31:0] n2889;
  wire [31:0] n2891;
  wire [31:0] n2893;
  wire [31:0] n2895;
  wire [30:0] n2896;
  wire [31:0] n2900;
  wire [31:0] n2901;
  wire [31:0] n2903;
  wire [31:0] n2904;
  wire [31:0] n2906;
  wire [31:0] n2908;
  wire [4:0] n2909;
  wire [30:0] n2910;
  wire [5:0] n2912;
  wire [5:0] n2913;
  wire [2:0] n2914;
  wire [30:0] n2915;
  wire n2917;
  wire [31:0] n2918;
  wire n2920;
  wire n2922;
  wire [31:0] n2923;
  wire n2925;
  wire [31:0] n2926;
  wire [31:0] n2928;
  wire n2930;
  wire [31:0] n2931;
  wire n2933;
  wire n2935;
  wire [31:0] n2936;
  wire n2938;
  wire [31:0] n2939;
  wire [31:0] n2941;
  wire n2943;
  wire [31:0] n2944;
  wire [31:0] n2945;
  wire n2946;
  wire n2948;
  wire [4:0] n2949;
  wire n2954;
  wire n2955;
  wire [6:0] n2957;
  wire [31:0] n2958;
  reg [31:0] n2959;
  wire [31:0] n2960;
  reg [31:0] n2961;
  wire n2962;
  reg n2963;
  reg n2965;
  wire n2967;
  wire [2:0] n2968;
  wire [1:0] n2970;
  wire [30:0] n2971;
  wire [4:0] n2972;
  wire n2976;
  wire n2977;
  wire n2979;
  wire [4:0] n2980;
  wire n2984;
  wire n2985;
  wire n2987;
  wire n2990;
  wire n2991;
  wire n2992;
  wire n2993;
  localparam [7:0] n2995 = 8'b00000000;
  wire [7:0] n2999;
  wire n3001;
  wire [5:0] n3002;
  wire [30:0] n3003;
  wire n3005;
  wire [31:0] n3006;
  wire [31:0] n3007;
  wire n3009;
  wire n3011;
  wire n3013;
  wire [2:0] n3014;
  wire [30:0] n3015;
  wire n3017;
  wire n3019;
  wire [2:0] n3020;
  wire [30:0] n3021;
  wire n3023;
  wire n3025;
  wire [4:0] n3026;
  reg n3028;
  wire [2:0] n3030;
  reg n3031;
  reg [7:0] n3033;
  wire n3035;
  wire n3037;
  wire [4:0] n3038;
  wire [30:0] n3039;
  wire n3041;
  wire [5:0] n3043;
  wire [4:0] n3044;
  wire [5:0] n3046;
  wire [2:0] n3047;
  wire [30:0] n3050;
  wire [31:0] n3051;
  wire [31:0] n3052;
  wire [31:0] n3053;
  wire [31:0] n3054;
  wire n3060;
  wire n3062;
  wire n3064;
  wire n3067;
  wire n3069;
  wire n3071;
  wire n3073;
  wire [6:0] n3074;
  reg [31:0] n3075;
  wire [31:0] n3076;
  wire n3078;
  wire n3080;
  wire [31:0] n3081;
  wire n3083;
  wire [30:0] n3084;
  wire [31:0] n3086;
  wire [31:0] n3088;
  wire [31:0] n3089;
  wire n3090;
  wire [31:0] n3091;
  wire [30:0] n3092;
  wire [31:0] n3093;
  wire [31:0] n3094;
  wire [31:0] n3096;
  wire [30:0] n3097;
  wire [31:0] n3098;
  wire [31:0] n3099;
  wire [31:0] n3100;
  wire [30:0] n3101;
  wire [31:0] n3102;
  wire [31:0] n3103;
  wire [31:0] n3104;
  wire [31:0] n3105;
  wire [5:0] n3107;
  wire [6:0] n3108;
  wire [6:0] n3110;
  wire [6:0] n3111;
  wire [30:0] n3112;
  wire n3114;
  wire [5:0] n3116;
  wire [5:0] n3118;
  wire [5:0] n3119;
  wire n3121;
  wire [4:0] n3122;
  wire [30:0] n3123;
  wire n3125;
  wire [5:0] n3127;
  wire [4:0] n3128;
  wire [5:0] n3130;
  wire [31:0] n3131;
  wire n3133;
  wire [30:0] n3134;
  wire [31:0] n3136;
  wire [31:0] n3138;
  wire n3139;
  wire [31:0] n3140;
  wire [31:0] n3141;
  wire [31:0] n3142;
  wire [30:0] n3143;
  wire [31:0] n3144;
  wire [31:0] n3145;
  wire [31:0] n3146;
  wire [31:0] n3148;
  wire [30:0] n3149;
  wire [31:0] n3150;
  wire [31:0] n3151;
  wire [31:0] n3152;
  wire [30:0] n3153;
  wire [31:0] n3154;
  wire [31:0] n3155;
  wire [31:0] n3156;
  wire [31:0] n3157;
  wire [31:0] n3159;
  wire [31:0] n3160;
  wire [5:0] n3162;
  wire [6:0] n3163;
  wire [6:0] n3165;
  wire [6:0] n3166;
  wire [30:0] n3167;
  wire n3169;
  wire [5:0] n3171;
  wire [5:0] n3173;
  wire [5:0] n3174;
  wire [2:0] n3175;
  wire [30:0] n3176;
  wire [4:0] n3178;
  wire [30:0] n3179;
  wire [31:0] n3190;
  wire n3192;
  wire [31:0] n3193;
  wire n3195;
  wire [31:0] n3197;
  wire [31:0] n3199;
  wire [31:0] n3201;
  wire [31:0] n3203;
  wire [30:0] n3205;
  wire [31:0] n3214;
  wire n3216;
  wire [31:0] n3217;
  wire n3219;
  wire [31:0] n3221;
  wire [31:0] n3223;
  wire [31:0] n3225;
  wire [31:0] n3227;
  wire [31:0] n3229;
  wire [30:0] n3230;
  wire [31:0] n3233;
  wire [31:0] n3234;
  wire [31:0] n3235;
  wire [31:0] n3236;
  wire n3238;
  wire n3240;
  wire n3242;
  wire [4:0] n3244;
  wire [30:0] n3245;
  wire [31:0] n3256;
  wire n3258;
  wire [31:0] n3259;
  wire n3261;
  wire [31:0] n3263;
  wire [31:0] n3265;
  wire [31:0] n3267;
  wire [31:0] n3269;
  wire [30:0] n3271;
  wire [31:0] n3280;
  wire n3282;
  wire [31:0] n3283;
  wire n3285;
  wire [31:0] n3287;
  wire [31:0] n3289;
  wire [31:0] n3291;
  wire [31:0] n3293;
  wire [31:0] n3295;
  wire [30:0] n3296;
  wire [31:0] n3300;
  wire [31:0] n3301;
  wire [31:0] n3303;
  wire [31:0] n3304;
  wire n3306;
  wire [5:0] n3307;
  wire n3309;
  wire n3311;
  wire n3314;
  wire [6:0] n3315;
  wire [31:0] n3316;
  reg [31:0] n3317;
  wire [31:0] n3318;
  reg [31:0] n3319;
  wire [31:0] n3320;
  reg [31:0] n3321;
  wire [5:0] n3322;
  reg [5:0] n3323;
  wire [31:0] n3324;
  reg [31:0] n3325;
  reg [5:0] n3326;
  reg n3329;
  reg [31:0] n3330;
  reg [31:0] n3331;
  reg [31:0] n3333;
  reg [31:0] n3335;
  wire n3337;
  wire [1:0] n3338;
  wire [30:0] n3339;
  wire n3340;
  wire [5:0] n3341;
  wire [5:0] n3342;
  wire n3343;
  wire n3344;
  wire n3345;
  wire [2:0] n3346;
  wire [30:0] n3347;
  wire n3349;
  wire n3350;
  wire [31:0] n3354;
  wire [31:0] n3355;
  wire [5:0] n3356;
  wire [5:0] n3357;
  wire n3358;
  wire n3359;
  wire n3362;
  wire [31:0] n3363;
  wire [31:0] n3366;
  wire [5:0] n3367;
  wire n3368;
  wire n3369;
  wire n3371;
  wire n3374;
  wire [31:0] n3376;
  wire [31:0] n3377;
  wire [31:0] n3378;
  wire [5:0] n3379;
  wire [5:0] n3380;
  wire n3382;
  wire n3384;
  wire n3386;
  wire [31:0] n3388;
  wire n3390;
  wire n3391;
  wire [5:0] n3392;
  wire [5:0] n3393;
  wire n3394;
  wire n3395;
  wire n3396;
  wire [2:0] n3397;
  wire [30:0] n3398;
  wire n3400;
  wire n3401;
  wire [31:0] n3402;
  wire [31:0] n3404;
  wire [31:0] n3405;
  wire [5:0] n3406;
  wire [5:0] n3407;
  wire n3410;
  wire [31:0] n3411;
  wire [31:0] n3413;
  wire [5:0] n3414;
  wire n3416;
  wire n3419;
  wire [31:0] n3420;
  wire [31:0] n3421;
  wire [5:0] n3422;
  wire [5:0] n3423;
  wire n3425;
  wire n3427;
  wire n3429;
  wire [2:0] n3430;
  wire n3432;
  localparam [7:0] n3434 = 8'b00000000;
  wire n3437;
  wire n3438;
  localparam [7:0] n3440 = 8'b00000000;
  wire n3443;
  wire n3445;
  wire n3446;
  wire n3449;
  wire n3452;
  wire n3454;
  wire n3455;
  wire n3456;
  wire n3457;
  wire [7:0] n3459;
  wire n3460;
  wire n3461;
  wire n3463;
  wire [7:0] n3465;
  wire [7:0] n3467;
  wire n3469;
  wire [2:0] n3470;
  wire [31:0] n3471;
  reg [31:0] n3472;
  wire [31:0] n3473;
  reg [31:0] n3474;
  wire [5:0] n3475;
  reg [5:0] n3476;
  wire [5:0] n3477;
  reg [5:0] n3478;
  wire n3479;
  reg n3480;
  wire n3481;
  reg n3482;
  reg n3484;
  reg [7:0] n3486;
  reg [7:0] n3488;
  reg n3490;
  reg n3492;
  reg [31:0] n3494;
  wire n3497;
  wire [2:0] n3498;
  wire [1:0] n3500;
  wire [2:0] n3502;
  wire [30:0] n3505;
  wire [31:0] n3506;
  wire [31:0] n3507;
  wire [31:0] n3508;
  wire [31:0] n3509;
  wire n3515;
  wire n3517;
  wire n3519;
  wire n3522;
  wire n3524;
  wire n3526;
  wire n3528;
  wire [6:0] n3529;
  reg [31:0] n3530;
  wire [31:0] n3531;
  wire n3533;
  wire n3535;
  wire [4:0] n3536;
  wire [30:0] n3537;
  wire n3540;
  wire [31:0] n3541;
  wire n3543;
  wire [31:0] n3544;
  wire n3546;
  wire [31:0] n3547;
  wire n3549;
  wire [5:0] n3550;
  wire [31:0] n3551;
  wire n3553;
  wire [31:0] n3554;
  wire n3556;
  wire [31:0] n3557;
  wire n3559;
  wire [31:0] n3560;
  wire [6:0] n3561;
  reg [31:0] n3562;
  wire n3564;
  wire [31:0] n3565;
  wire n3567;
  wire [31:0] n3568;
  wire n3570;
  wire [31:0] n3571;
  wire n3572;
  wire n3574;
  wire [2:0] n3576;
  wire n3577;
  reg n3578;
  reg [31:0] n3579;
  wire [4:0] n3581;
  wire [5:0] n3582;
  wire [30:0] n3583;
  wire [31:0] n3594;
  wire n3596;
  wire [31:0] n3597;
  wire n3599;
  wire [31:0] n3601;
  wire [31:0] n3603;
  wire [31:0] n3605;
  wire [31:0] n3607;
  wire [30:0] n3609;
  wire [31:0] n3618;
  wire n3620;
  wire [31:0] n3621;
  wire n3623;
  wire [31:0] n3625;
  wire [31:0] n3627;
  wire [31:0] n3629;
  wire [31:0] n3631;
  wire [31:0] n3633;
  wire [30:0] n3634;
  wire [31:0] n3637;
  wire [31:0] n3638;
  wire [31:0] n3639;
  wire [31:0] n3640;
  wire n3642;
  wire n3644;
  wire n3646;
  wire n3648;
  wire [5:0] n3649;
  wire n3651;
  wire n3654;
  wire n3657;
  wire [6:0] n3659;
  wire [31:0] n3660;
  reg [31:0] n3661;
  wire [31:0] n3662;
  reg [31:0] n3663;
  wire [31:0] n3664;
  reg [31:0] n3665;
  wire [31:0] n3666;
  reg [31:0] n3667;
  wire [5:0] n3668;
  reg [5:0] n3669;
  wire [5:0] n3670;
  reg [5:0] n3671;
  wire [31:0] n3672;
  reg [31:0] n3673;
  wire [31:0] n3674;
  reg [31:0] n3675;
  wire [31:0] n3676;
  reg [31:0] n3677;
  reg [5:0] n3678;
  reg n3681;
  reg [31:0] n3682;
  reg [31:0] n3683;
  wire n3685;
  wire [5:0] n3686;
  wire [31:0] n3687;
  wire [2:0] n3688;
  wire [30:0] n3689;
  wire [4:0] n3691;
  wire [2:0] n3692;
  wire [30:0] n3693;
  wire [31:0] n3704;
  wire n3706;
  wire [31:0] n3707;
  wire n3709;
  wire [31:0] n3711;
  wire [31:0] n3713;
  wire [31:0] n3715;
  wire [31:0] n3717;
  wire [30:0] n3719;
  wire [31:0] n3728;
  wire n3730;
  wire [31:0] n3731;
  wire n3733;
  wire [31:0] n3735;
  wire [31:0] n3737;
  wire [31:0] n3739;
  wire [31:0] n3741;
  wire [31:0] n3743;
  wire [30:0] n3744;
  wire [31:0] n3747;
  wire [31:0] n3748;
  wire [31:0] n3749;
  wire [31:0] n3750;
  wire n3752;
  wire n3754;
  wire n3756;
  wire [4:0] n3758;
  wire [2:0] n3759;
  wire [30:0] n3760;
  wire [31:0] n3771;
  wire n3773;
  wire [31:0] n3774;
  wire n3776;
  wire [31:0] n3778;
  wire [31:0] n3780;
  wire [31:0] n3782;
  wire [31:0] n3784;
  wire [30:0] n3786;
  wire [31:0] n3795;
  wire n3797;
  wire [31:0] n3798;
  wire n3800;
  wire [31:0] n3802;
  wire [31:0] n3804;
  wire [31:0] n3806;
  wire [31:0] n3808;
  wire [31:0] n3810;
  wire [30:0] n3811;
  wire [31:0] n3815;
  wire [31:0] n3816;
  wire [31:0] n3818;
  wire [31:0] n3819;
  wire n3821;
  wire n3824;
  wire [5:0] n3825;
  wire n3828;
  wire [1:0] n3829;
  wire n3832;
  wire n3833;
  wire [6:0] n3834;
  wire [31:0] n3835;
  reg [31:0] n3836;
  wire [31:0] n3837;
  reg [31:0] n3838;
  wire [31:0] n3839;
  reg [31:0] n3840;
  wire [31:0] n3841;
  reg [31:0] n3842;
  wire n3843;
  reg n3844;
  wire [5:0] n3845;
  reg [5:0] n3846;
  wire [1:0] n3847;
  reg [1:0] n3848;
  reg n3849;
  reg [31:0] n3850;
  reg [31:0] n3851;
  reg [31:0] n3853;
  reg [31:0] n3855;
  wire n3857;
  wire [2:0] n3858;
  wire [30:0] n3859;
  wire n3861;
  wire n3862;
  wire [31:0] n3894;
  wire [31:0] n3895;
  wire [6:0] n3896;
  wire [31:0] n3897;
  reg [31:0] n3898;
  wire [31:0] n3899;
  reg [31:0] n3900;
  wire [31:0] n3901;
  reg [31:0] n3902;
  wire [31:0] n3903;
  reg [31:0] n3904;
  wire [5:0] n3905;
  reg [5:0] n3906;
  wire [5:0] n3907;
  reg [5:0] n3908;
  wire [31:0] n3909;
  reg [31:0] n3910;
  wire [31:0] n3911;
  reg [31:0] n3912;
  wire [31:0] n3913;
  reg [31:0] n3914;
  wire n3915;
  reg n3916;
  wire n3917;
  reg n3918;
  reg [31:0] n3919;
  wire [5:0] n3920;
  reg [5:0] n3921;
  wire [1:0] n3922;
  reg [1:0] n3923;
  reg n3924;
  reg [5:0] n3925;
  reg n3927;
  reg n3930;
  reg [31:0] n3938;
  reg [31:0] n3939;
  reg [31:0] n3941;
  reg [31:0] n3943;
  reg [7:0] n3945;
  reg [7:0] n3947;
  reg n3949;
  reg n3951;
  reg [31:0] n3953;
  wire [31:0] n3959;
  wire n3961;
  wire [31:0] n3962;
  wire [31:0] n3964;
  wire [31:0] n3965;
  wire [31:0] n3967;
  wire [31:0] n3968;
  wire n3969;
  wire [5:0] n3973;
  wire [5:0] n3974;
  wire n3975;
  wire [5:0] n3976;
  wire [5:0] n3978;
  wire [5:0] n3979;
  wire [5:0] n3980;
  wire [32:0] n3981;
  wire [5:0] n3982;
  wire [5:0] n3983;
  wire [32:0] n3984;
  wire [32:0] n3985;
  wire n3986;
  wire n3988;
  wire [32:0] n3989;
  wire [32:0] n3990;
  wire n3991;
  wire [5:0] n3993;
  wire [5:0] n3994;
  wire n3995;
  wire [5:0] n3996;
  wire [5:0] n3997;
  wire [5:0] n3999;
  wire [5:0] n4000;
  wire [5:0] n4001;
  wire [5:0] n4002;
  wire [31:0] n4003;
  wire [31:0] n4004;
  wire n4005;
  wire n4006;
  wire [3:0] n4007;
  wire [3:0] n4008;
  wire n4009;
  wire [287:0] n4010;
  wire [242:0] n4011;
  wire [242:0] n4012;
  wire [242:0] n4013;
  wire [3:0] n4014;
  wire [3:0] n4015;
  wire [40:0] n4016;
  wire n4017;
  wire [40:0] n4018;
  wire [40:0] n4019;
  wire n4020;
  wire [31:0] n4036;
  wire [31:0] n4038;
  wire [31:0] n4040;
  wire [31:0] n4042;
  wire [7:0] n4044;
  wire [7:0] n4046;
  wire n4048;
  wire n4050;
  wire [31:0] n4052;
  wire [287:0] n4058;
  wire [287:0] n4059;
  wire [287:0] n4060;
  wire n4061;
  wire [31:0] n4077;
  wire [31:0] n4080;
  wire [31:0] n4083;
  wire [31:0] n4086;
  wire [7:0] n4089;
  wire [7:0] n4092;
  wire n4095;
  wire n4098;
  wire [31:0] n4101;
  wire [31:0] n4108;
  wire [31:0] n4109;
  wire [31:0] n4110;
  wire [2:0] n4111;
  wire [2:0] n4113;
  wire [95:0] n4114;
  wire [95:0] n4115;
  wire [95:0] n4116;
  wire [2:0] n4117;
  wire [2:0] n4118;
  wire [31:0] n4120;
  wire [2:0] n4121;
  wire [127:0] n4122;
  wire [582:0] n4123;
  wire [2:0] n4124;
  wire [30:0] n4125;
  wire n4127;
  wire n4128;
  wire [582:0] n4129;
  wire [2:0] n4130;
  wire [1:0] n4132;
  wire [1:0] n4134;
  wire [127:0] n4136;
  wire [582:0] n4138;
  wire [2:0] n4139;
  wire [2:0] n4141;
  wire [127:0] n4142;
  wire [127:0] n4143;
  wire [2:0] n4144;
  wire [2:0] n4145;
  wire [30:0] n4146;
  wire n4148;
  wire n4149;
  wire [31:0] n4150;
  wire [31:0] n4151;
  wire [31:0] n4152;
  wire [2:0] n4153;
  wire [2:0] n4155;
  wire [95:0] n4156;
  wire [95:0] n4157;
  wire [95:0] n4158;
  wire [2:0] n4159;
  wire [31:0] n4160;
  wire [582:0] n4161;
  wire [2:0] n4162;
  wire [1:0] n4164;
  wire [1:0] n4166;
  wire [127:0] n4168;
  wire [582:0] n4170;
  wire [2:0] n4171;
  wire [2:0] n4173;
  wire [127:0] n4174;
  wire [127:0] n4175;
  wire [2:0] n4176;
  localparam [582:0] n4177 = 583'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
  wire [127:0] n4179;
  wire [314:0] n4181;
  wire [2:0] n4182;
  wire [127:0] n4185;
  wire [2:0] n4186;
  wire [582:0] n4187;
  wire [582:0] n4188;
  wire [582:0] n4189;
  wire n4200;
  wire [582:0] n4202;
  reg [582:0] n4205;
  wire n4206;
  wire n4207;
  wire n4208;
  wire n4209;
  wire n4210;
  wire n4211;
  wire n4212;
  wire n4213;
  wire n4214;
  wire n4215;
  wire n4216;
  wire n4217;
  wire n4218;
  wire n4219;
  wire n4220;
  wire n4221;
  wire n4222;
  wire n4223;
  wire n4224;
  wire n4225;
  wire n4226;
  wire [3:0] n4227;
  wire [31:0] n4228;
  wire [4:0] n4230;
  wire [31:0] n4231;
  wire [31:0] n4232;
  wire [31:0] n4233;
  wire [4:0] n4235;
  wire [31:0] n4236;
  wire [31:0] n4237;
  wire [31:0] n4238;
  wire [4:0] n4240;
  wire [31:0] n4241;
  wire [31:0] n4242;
  wire n4243;
  wire n4244;
  wire n4245;
  wire n4246;
  wire n4247;
  wire n4248;
  wire n4249;
  wire n4250;
  wire n4251;
  wire n4252;
  wire n4253;
  wire n4254;
  wire n4255;
  wire n4256;
  wire n4257;
  wire n4258;
  wire n4259;
  wire n4260;
  wire n4261;
  wire n4262;
  wire n4263;
  wire n4264;
  wire n4265;
  wire n4266;
  wire n4267;
  wire n4268;
  wire n4269;
  wire n4270;
  wire n4271;
  wire n4272;
  wire n4273;
  wire n4274;
  wire n4275;
  wire n4276;
  wire n4277;
  wire n4278;
  wire n4279;
  wire n4280;
  wire [7:0] n4281;
  wire [31:0] n4282;
  wire [4:0] n4284;
  wire [31:0] n4285;
  wire [31:0] n4286;
  wire [31:0] n4287;
  wire [4:0] n4289;
  wire [31:0] n4290;
  wire [31:0] n4291;
  wire [31:0] n4292;
  wire [4:0] n4294;
  wire [31:0] n4295;
  wire [31:0] n4296;
  wire [31:0] n4297;
  wire [4:0] n4299;
  wire [31:0] n4300;
  wire [31:0] n4301;
  wire n4302;
  wire n4303;
  wire n4304;
  wire n4305;
  wire n4306;
  wire n4307;
  wire n4308;
  wire n4309;
  wire n4310;
  wire n4311;
  wire n4312;
  wire n4313;
  wire n4314;
  wire n4315;
  wire n4316;
  wire n4317;
  wire n4318;
  wire n4319;
  wire n4320;
  wire n4321;
  wire n4322;
  wire n4323;
  wire n4324;
  wire n4325;
  wire n4326;
  wire n4327;
  wire n4328;
  wire n4329;
  wire n4330;
  wire n4331;
  wire n4332;
  wire n4333;
  wire n4334;
  wire n4335;
  wire [7:0] n4336;
  wire n4337;
  wire n4338;
  wire n4339;
  wire n4340;
  wire n4341;
  wire n4342;
  wire n4343;
  wire n4344;
  wire n4345;
  wire n4346;
  wire n4347;
  wire n4348;
  wire n4349;
  wire n4350;
  wire n4351;
  wire n4352;
  wire n4353;
  wire n4354;
  wire n4355;
  wire n4356;
  wire n4357;
  wire n4358;
  wire n4359;
  wire n4360;
  wire n4361;
  wire n4362;
  wire n4363;
  wire n4364;
  wire n4365;
  wire n4366;
  wire n4367;
  wire n4368;
  wire n4369;
  wire n4370;
  wire [7:0] n4371;
  wire n4372;
  wire [31:0] n4373;
  wire [4:0] n4375;
  wire [31:0] n4376;
  wire [31:0] n4377;
  wire [31:0] n4378;
  wire [4:0] n4380;
  wire [31:0] n4381;
  wire [31:0] n4382;
  wire [31:0] n4383;
  wire [4:0] n4385;
  wire [31:0] n4386;
  wire [31:0] n4387;
  wire [31:0] n4388;
  wire [4:0] n4390;
  wire [31:0] n4391;
  wire [31:0] n4392;
  wire [31:0] n4393;
  wire [4:0] n4395;
  wire [31:0] n4396;
  wire [31:0] n4397;
  wire [31:0] n4398;
  wire [4:0] n4400;
  wire [31:0] n4401;
  wire [31:0] n4402;
  wire [31:0] n4403;
  wire [4:0] n4405;
  wire [31:0] n4406;
  wire [31:0] n4407;
  wire n4408;
  wire n4409;
  wire n4410;
  wire n4411;
  wire n4412;
  wire n4413;
  wire n4414;
  wire n4415;
  wire [31:0] n4416;
  wire [31:0] n4417;
  wire [31:0] n4418;
  wire [31:0] n4419;
  wire [31:0] n4420;
  wire [31:0] n4421;
  wire [31:0] n4422;
  wire [31:0] n4423;
  wire [127:0] n4424;
  wire n4425;
  wire n4426;
  wire n4427;
  wire n4428;
  wire n4429;
  wire n4430;
  wire n4431;
  wire n4432;
  wire [31:0] n4433;
  wire [31:0] n4434;
  wire [31:0] n4435;
  wire [31:0] n4436;
  wire [31:0] n4437;
  wire [31:0] n4438;
  wire [31:0] n4439;
  wire [31:0] n4440;
  wire [127:0] n4441;
  assign pc_out = n2683; //(module output)
  assign out_mask = n4077; //(module output)
  assign out_val = n4080; //(module output)
  assign dir_mask = n4083; //(module output)
  assign dir_val = n4086; //(module output)
  assign irq_set = n4089; //(module output)
  assign irq_clr = n4092; //(module output)
  assign tx_level = n2686; //(module output)
  assign rx_data = n2688; //(module output)
  assign rx_level = n2687; //(module output)
  assign pc_dbg = n2684; //(module output)
  assign f_dbg = n2685; //(module output)
  /*# engine.vhdl:11:8 */
  assign n2670 = {\cfg[nco_inc] , \cfg[pull_thresh] , \cfg[push_thresh] , \cfg[wrap_bottom] , \cfg[wrap_top] , \cfg[pair] , \cfg[out_right] , \cfg[in_right] , \cfg[side_opt] , \cfg[side_n] , \cfg[set_count] , \cfg[out_count] , \cfg[jmp_pin] , \cfg[side_base] , \cfg[set_base] , \cfg[out_base] , \cfg[in_base] };
  /*# engine.vhdl:72:12 */
  assign r = n4205; // (signal)
  /*# engine.vhdl:72:15 */
  assign rin = n4189; // (signal)
  /*# engine.vhdl:89:17 */
  assign n2683 = r[5:0]; // extract
  /*# engine.vhdl:90:17 */
  assign n2684 = r[5:0]; // extract
  /*# engine.vhdl:91:17 */
  assign n2685 = r[242]; // extract
  /*# engine.vhdl:92:19 */
  assign n2686 = r[579:577]; // extract
  /*# engine.vhdl:93:19 */
  assign n2687 = r[582:580]; // extract
  /*# engine.vhdl:94:21 */
  assign n2688 = r[576:545]; // extract
  /*# engine.vhdl:166:21 */
  assign n2728 = r[320]; // extract
  /*# engine.vhdl:167:21 */
  assign n2729 = r[319:288]; // extract
  /*# engine.vhdl:168:31 */
  assign n2730 = r[320]; // extract
  /*# engine.vhdl:168:40 */
  assign n2731 = ~n2730;
  /*# engine.vhdl:168:25 */
  assign n2732 = n2731 & enable;
  /*# engine.vhdl:168:52 */
  assign n2733 = r[285:280]; // extract
  /*# engine.vhdl:168:58 */
  assign n2734 = {25'b0, n2733};  // uext
  /*# engine.vhdl:168:58 */
  assign n2736 = $unsigned(n2734) < $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:168:46 */
  assign n2737 = n2736 & n2732;
  /*# engine.vhdl:169:36 */
  assign n2738 = r[284:280]; // extract
  /*# engine.vhdl:170:23 */
  assign n2744 = n4206 != n4207;
  /*# engine.vhdl:171:41 */
  assign n2747 = r[286]; // extract
  /*# engine.vhdl:171:31 */
  assign n2748 = n2747 & n4208;
  /*# engine.vhdl:171:63 */
  assign n2751 = ~n4209;
  /*# engine.vhdl:171:79 */
  assign n2752 = r[287]; // extract
  /*# engine.vhdl:171:69 */
  assign n2753 = n2752 & n2751;
  /*# engine.vhdl:171:52 */
  assign n2754 = n2748 | n2753;
  /*# engine.vhdl:170:34 */
  assign n2755 = n2754 & n2744;
  /*# engine.vhdl:173:32 */
  assign n2757 = tb24 - 32'b00000000000000000000000100000000;
  /*# engine.vhdl:168:9 */
  assign n2759 = n2762 ? 1'b1 : n2728;
  /*# engine.vhdl:168:9 */
  assign n2760 = n2763 ? n2757 : n2729;
  /*# engine.vhdl:168:9 */
  assign n2762 = n2755 & n2737;
  /*# engine.vhdl:168:9 */
  assign n2763 = n2755 & n2737;
  /*# engine.vhdl:182:16 */
  assign n2767 = n2670[95:64]; // extract
  /*# engine.vhdl:182:24 */
  assign n2769 = n2767 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:182:29 */
  assign n2770 = enable & n2769;
  /*# engine.vhdl:183:31 */
  assign n2771 = r[279:248]; // extract
  /*# engine.vhdl:183:27 */
  assign n2773 = {1'b0, n2771};
  /*# engine.vhdl:183:49 */
  assign n2774 = n2670[95:64]; // extract
  /*# engine.vhdl:183:43 */
  assign n2776 = {1'b0, n2774};
  /*# engine.vhdl:183:36 */
  assign n2777 = n2773 + n2776;
  /*# engine.vhdl:184:27 */
  assign n2778 = n2777[32]; // extract
  /*# engine.vhdl:185:27 */
  assign n2779 = n2777[31:0]; // extract
  /*# engine.vhdl:97:18 */
  assign n2780 = r[279:248]; // extract
  /*# engine.vhdl:182:9 */
  assign n2781 = n2770 ? n2779 : n2780;
  /*# engine.vhdl:97:18 */
  assign n2782 = r[287:280]; // extract
  /*# engine.vhdl:97:18 */
  assign n2783 = r[247:0]; // extract
  /*# engine.vhdl:182:9 */
  assign n2785 = n2770 ? n2778 : 1'b0;
  /*# engine.vhdl:188:41 */
  assign n2788 = instr[15:13]; // extract
  /*# engine.vhdl:189:30 */
  assign n2790 = instr[12:9]; // extract
  /*# engine.vhdl:193:18 */
  assign n2792 = r[246:243]; // extract
  /*# engine.vhdl:193:24 */
  assign n2793 = {27'b0, n2792};  // uext
  /*# engine.vhdl:193:24 */
  assign n2795 = n2793 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:194:30 */
  assign n2796 = r[246:243]; // extract
  /*# engine.vhdl:194:36 */
  assign n2798 = n2796 - 4'b0001;
  /*# engine.vhdl:197:43 */
  assign n2799 = n2670[35:34]; // extract
  /*# engine.vhdl:197:17 */
  assign n2801 = {1'b0, n2799};  // uext
  /*# engine.vhdl:198:24 */
  assign n2802 = n2670[36]; // extract
  /*# engine.vhdl:199:40 */
  assign n2803 = {29'b0, n2801};  // uext
  /*# engine.vhdl:199:40 */
  assign n2805 = n2803 + 32'b00000000000000000000000000000001;
  /*# engine.vhdl:199:21 */
  assign n2806 = n2805[2:0];  // trunc
  /*# engine.vhdl:198:17 */
  assign n2807 = n2802 ? n2806 : n2801;
  /*# engine.vhdl:201:66 */
  assign n2808 = {28'b0, n2807};  // uext
  /*# engine.vhdl:201:34 */
  assign n2810 = 4'b1111 >> n2808;
  /*# engine.vhdl:201:30 */
  assign n2811 = n2790 & n2810;
  /*# engine.vhdl:202:45 */
  assign n2812 = {29'b0, n2807};  // uext
  /*# engine.vhdl:202:45 */
  assign n2814 = 32'b00000000000000000000000000000100 - n2812;
  /*# engine.vhdl:202:43 */
  assign n2815 = n2814[30:0];  // trunc
  /*# engine.vhdl:202:28 */
  assign n2816 = n2790 >> n2815;
  /*# engine.vhdl:203:36 */
  assign n2817 = {29'b0, n2807};  // uext
  /*# engine.vhdl:203:36 */
  assign n2819 = n2817 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:24 */
  assign n2820 = n2670[36]; // extract
  /*# engine.vhdl:204:51 */
  assign n2821 = {29'b0, n2807};  // uext
  /*# engine.vhdl:204:51 */
  assign n2823 = n2821 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:204:39 */
  assign n2824 = n2823 & n2820;
  /*# engine.vhdl:205:54 */
  assign n2825 = n2670[35:34]; // extract
  /*# engine.vhdl:206:43 */
  assign n2829 = n2670[35:34]; // extract
  /*# engine.vhdl:204:17 */
  assign n2834 = n2824 ? n4210 : n2819;
  /*# engine.vhdl:204:17 */
  assign n2835 = n2824 ? n4227 : n2816;
  /*# engine.vhdl:208:36 */
  assign n2836 = n2670[35:34]; // extract
  /*# engine.vhdl:208:43 */
  assign n2837 = {29'b0, n2836};  // uext
  /*# engine.vhdl:208:43 */
  assign n2839 = n2837 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:208:28 */
  assign n2840 = n2839 & n2834;
  /*# engine.vhdl:209:36 */
  assign n2842 = n2670[19:15]; // extract
  /*# engine.vhdl:209:62 */
  assign n2843 = n2670[35:34]; // extract
  /*# engine.vhdl:209:47 */
  assign n2844 = {29'b0, n2843};  // uext
  /*# engine.vhdl:209:71 */
  assign n2845 = {28'b0, n2835};  // uext
  /*# engine.vhdl:78:18 */
  assign n2856 = {1'b0, n2844};  // uext
  /*# engine.vhdl:78:18 */
  assign n2858 = $signed(n2856) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n2859 = {1'b0, n2844};  // uext
  /*# engine.vhdl:80:21 */
  assign n2861 = $signed(n2859) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n2863 = 32'b00000000000000000000000000000001 << n2844;
  /*# engine.vhdl:81:56 */
  assign n2865 = n2863 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n2867 = n2861 ? n2865 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n2869 = n2858 ? 32'b11111111111111111111111111111111 : n2867;
  /*# engine.vhdl:84:35 */
  assign n2871 = {26'b0, n2842};  // uext
  /*# engine.vhdl:78:18 */
  assign n2880 = {1'b0, n2844};  // uext
  /*# engine.vhdl:78:18 */
  assign n2882 = $signed(n2880) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n2883 = {1'b0, n2844};  // uext
  /*# engine.vhdl:80:21 */
  assign n2885 = $signed(n2883) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n2887 = 32'b00000000000000000000000000000001 << n2844;
  /*# engine.vhdl:81:56 */
  assign n2889 = n2887 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n2891 = n2885 ? n2889 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n2893 = n2882 ? 32'b11111111111111111111111111111111 : n2891;
  /*# engine.vhdl:86:30 */
  assign n2895 = n2845 & n2893;
  /*# engine.vhdl:86:37 */
  assign n2896 = {26'b0, n2842};  // uext
  /*# engine.vhdl:139:26 */
  assign n2900 = 32'b00000000000000000000000000000000 | n4232;
  /*# engine.vhdl:140:31 */
  assign n2901 = ~n4232;
  /*# engine.vhdl:140:27 */
  assign n2903 = 32'b00000000000000000000000000000000 & n2901;
  /*# engine.vhdl:140:39 */
  assign n2904 = n2903 | n4237;
  /*# engine.vhdl:208:17 */
  assign n2906 = n2840 ? n2900 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:208:17 */
  assign n2908 = n2840 ? n2904 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:212:59 */
  assign n2909 = n2670[4:0]; // extract
  /*# engine.vhdl:212:44 */
  assign n2910 = {26'b0, n2909};  // uext
  /*# engine.vhdl:215:28 */
  assign n2912 = r[5:0]; // extract
  /*# engine.vhdl:219:35 */
  assign n2913 = instr[5:0]; // extract
  /*# engine.vhdl:220:44 */
  assign n2914 = instr[8:6]; // extract
  /*# engine.vhdl:220:30 */
  assign n2915 = {28'b0, n2914};  // uext
  /*# engine.vhdl:221:29 */
  assign n2917 = n2915 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:222:49 */
  assign n2918 = r[37:6]; // extract
  /*# engine.vhdl:222:51 */
  assign n2920 = n2918 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:222:29 */
  assign n2922 = n2915 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:223:49 */
  assign n2923 = r[37:6]; // extract
  /*# engine.vhdl:223:51 */
  assign n2925 = n2923 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:223:66 */
  assign n2926 = r[37:6]; // extract
  /*# engine.vhdl:223:68 */
  assign n2928 = n2926 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:223:29 */
  assign n2930 = n2915 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:224:49 */
  assign n2931 = r[69:38]; // extract
  /*# engine.vhdl:224:51 */
  assign n2933 = n2931 == 32'b00000000000000000000000000000000;
  /*# engine.vhdl:224:29 */
  assign n2935 = n2915 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:225:49 */
  assign n2936 = r[69:38]; // extract
  /*# engine.vhdl:225:51 */
  assign n2938 = n2936 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:225:66 */
  assign n2939 = r[69:38]; // extract
  /*# engine.vhdl:225:68 */
  assign n2941 = n2939 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:225:29 */
  assign n2943 = n2915 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:226:49 */
  assign n2944 = r[37:6]; // extract
  /*# engine.vhdl:226:56 */
  assign n2945 = r[69:38]; // extract
  /*# engine.vhdl:226:51 */
  assign n2946 = n2944 != n2945;
  /*# engine.vhdl:226:29 */
  assign n2948 = n2915 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:227:66 */
  assign n2949 = n2670[24:20]; // extract
  /*# engine.vhdl:227:29 */
  assign n2954 = n2915 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:228:54 */
  assign n2955 = r[242]; // extract
  /*# engine.vhdl:220:25 */
  assign n2957 = {n2954, n2948, n2943, n2935, n2930, n2922, n2917};
  /*# engine.vhdl:97:18 */
  assign n2958 = r[37:6]; // extract
  /*# engine.vhdl:220:25 */
  always @*
    case (n2957)
      7'b1000000: n2959 = n2958;
      7'b0100000: n2959 = n2958;
      7'b0010000: n2959 = n2958;
      7'b0001000: n2959 = n2958;
      7'b0000100: n2959 = n2928;
      7'b0000010: n2959 = n2958;
      7'b0000001: n2959 = n2958;
      default: n2959 = n2958;
    endcase
  /*# engine.vhdl:97:18 */
  assign n2960 = r[69:38]; // extract
  /*# engine.vhdl:220:25 */
  always @*
    case (n2957)
      7'b1000000: n2961 = n2960;
      7'b0100000: n2961 = n2960;
      7'b0010000: n2961 = n2941;
      7'b0001000: n2961 = n2960;
      7'b0000100: n2961 = n2960;
      7'b0000010: n2961 = n2960;
      7'b0000001: n2961 = n2960;
      default: n2961 = n2960;
    endcase
  /*# engine.vhdl:97:18 */
  assign n2962 = r[242]; // extract
  /*# engine.vhdl:220:25 */
  always @*
    case (n2957)
      7'b1000000: n2963 = n2962;
      7'b0100000: n2963 = n2962;
      7'b0010000: n2963 = n2962;
      7'b0001000: n2963 = n2962;
      7'b0000100: n2963 = n2962;
      7'b0000010: n2963 = n2962;
      7'b0000001: n2963 = n2962;
      default: n2963 = 1'b0;
    endcase
  /*# engine.vhdl:220:25 */
  always @*
    case (n2957)
      7'b1000000: n2965 = n4243;
      7'b0100000: n2965 = n2946;
      7'b0010000: n2965 = n2938;
      7'b0001000: n2965 = n2933;
      7'b0000100: n2965 = n2925;
      7'b0000010: n2965 = n2920;
      7'b0000001: n2965 = 1'b1;
      default: n2965 = n2955;
    endcase
  /*# engine.vhdl:218:21 */
  assign n2967 = n2788 == 3'b000;
  /*# engine.vhdl:232:46 */
  assign n2968 = instr[2:0]; // extract
  /*# engine.vhdl:233:44 */
  assign n2970 = instr[7:6]; // extract
  /*# engine.vhdl:233:30 */
  assign n2971 = {29'b0, n2970};  // uext
  /*# engine.vhdl:234:63 */
  assign n2972 = instr[4:0]; // extract
  /*# engine.vhdl:234:83 */
  assign n2976 = instr[8]; // extract
  /*# engine.vhdl:234:78 */
  assign n2977 = n4244 == n2976;
  /*# engine.vhdl:234:29 */
  assign n2979 = n2971 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:235:63 */
  assign n2980 = instr[4:0]; // extract
  /*# engine.vhdl:235:83 */
  assign n2984 = instr[8]; // extract
  /*# engine.vhdl:235:78 */
  assign n2985 = n4245 == n2984;
  /*# engine.vhdl:235:29 */
  assign n2987 = n2971 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:237:56 */
  assign n2990 = instr[8]; // extract
  /*# engine.vhdl:237:51 */
  assign n2991 = n4246 == n2990;
  /*# engine.vhdl:238:46 */
  assign n2992 = instr[8]; // extract
  /*# engine.vhdl:238:39 */
  assign n2993 = n2992 & n2991;
  /*# engine.vhdl:238:33 */
  assign n2999 = n2993 ? n4281 : 8'b00000000;
  /*# engine.vhdl:236:29 */
  assign n3001 = n2971 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:242:52 */
  assign n3002 = instr[5:0]; // extract
  /*# engine.vhdl:242:38 */
  assign n3003 = {25'b0, n3002};  // uext
  /*# engine.vhdl:243:37 */
  assign n3005 = n3003 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:245:64 */
  assign n3006 = r[177:146]; // extract
  /*# engine.vhdl:245:60 */
  assign n3007 = tb24 - n3006;
  /*# engine.vhdl:246:52 */
  assign n3009 = $signed(n3007) >= $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:244:37 */
  assign n3011 = n3003 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:247:37 */
  assign n3013 = n3003 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:248:55 */
  assign n3014 = r[579:577]; // extract
  /*# engine.vhdl:248:60 */
  assign n3015 = {28'b0, n3014};  // uext
  /*# engine.vhdl:248:60 */
  assign n3017 = n3015 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:248:37 */
  assign n3019 = n3003 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:249:55 */
  assign n3020 = r[582:580]; // extract
  /*# engine.vhdl:249:60 */
  assign n3021 = {28'b0, n3020};  // uext
  /*# engine.vhdl:249:60 */
  assign n3023 = $unsigned(n3021) < $unsigned(31'b0000000000000000000000000000100);
  /*# engine.vhdl:249:37 */
  assign n3025 = n3003 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:242:33 */
  assign n3026 = {n3025, n3019, n3013, n3011, n3005};
  /*# engine.vhdl:242:33 */
  always @*
    case (n3026)
      5'b10000: n3028 = n3023;
      5'b01000: n3028 = n3017;
      5'b00100: n3028 = n2759;
      5'b00010: n3028 = n3009;
      5'b00001: n3028 = n2785;
      default: n3028 = 1'b1;
    endcase
  /*# engine.vhdl:233:25 */
  assign n3030 = {n3001, n2987, n2979};
  /*# engine.vhdl:233:25 */
  always @*
    case (n3030)
      3'b100: n3031 = n2991;
      3'b010: n3031 = n2985;
      3'b001: n3031 = n2977;
      default: n3031 = n3028;
    endcase
  /*# engine.vhdl:233:25 */
  always @*
    case (n3030)
      3'b100: n3033 = n2999;
      3'b010: n3033 = 8'b00000000;
      3'b001: n3033 = 8'b00000000;
      default: n3033 = 8'b00000000;
    endcase
  /*# engine.vhdl:253:34 */
  assign n3035 = ~n3031;
  /*# engine.vhdl:231:21 */
  assign n3037 = n2788 == 3'b001;
  /*# engine.vhdl:256:43 */
  assign n3038 = instr[4:0]; // extract
  /*# engine.vhdl:256:56 */
  assign n3039 = {26'b0, n3038};  // uext
  /*# engine.vhdl:256:56 */
  assign n3041 = n3039 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:256:35 */
  assign n3043 = n3041 ? 6'b100000 : n3046;
  /*# engine.vhdl:256:79 */
  assign n3044 = instr[4:0]; // extract
  /*# engine.vhdl:256:60 */
  assign n3046 = {1'b0, n3044};  // uext
  /*# engine.vhdl:257:47 */
  assign n3047 = instr[8:6]; // extract
  /*# engine.vhdl:258:42 */
  assign n3050 = {28'b0, n3047};  // uext
  /*# engine.vhdl:258:55 */
  assign n3051 = r[37:6]; // extract
  /*# engine.vhdl:258:60 */
  assign n3052 = r[69:38]; // extract
  /*# engine.vhdl:258:71 */
  assign n3053 = r[101:70]; // extract
  /*# engine.vhdl:258:78 */
  assign n3054 = r[133:102]; // extract
  /*# engine.vhdl:147:17 */
  assign n3060 = n3050 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:148:17 */
  assign n3062 = n3050 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:149:17 */
  assign n3064 = n3050 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:150:17 */
  assign n3067 = n3050 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:151:17 */
  assign n3069 = n3050 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:152:17 */
  assign n3071 = n3050 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:153:17 */
  assign n3073 = n3050 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:146:13 */
  assign n3074 = {n3073, n3071, n3069, n3067, n3064, n3062, n3060};
  /*# engine.vhdl:146:13 */
  always @*
    case (n3074)
      7'b1000000: n3075 = n3053;
      7'b0100000: n3075 = tb24;
      7'b0010000: n3075 = n2760;
      7'b0001000: n3075 = 32'b00000000000000000000000000000000;
      7'b0000100: n3075 = n3052;
      7'b0000010: n3075 = n3051;
      7'b0000001: n3075 = n4242;
      default: n3075 = n3054;
    endcase
  /*# engine.vhdl:259:33 */
  assign n3076 = {29'b0, n3047};  // uext
  /*# engine.vhdl:259:33 */
  assign n3078 = n3076 == 32'b00000000000000000000000000000100;
  /*# engine.vhdl:259:25 */
  assign n3080 = n3078 ? 1'b0 : n2759;
  /*# engine.vhdl:262:32 */
  assign n3081 = {26'b0, n3043};  // uext
  /*# engine.vhdl:262:32 */
  assign n3083 = $signed(n3081) < $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:263:80 */
  assign n3084 = {25'b0, n3043};  // uext
  /*# engine.vhdl:263:49 */
  assign n3086 = 32'b00000000000000000000000000000001 << n3084;
  /*# engine.vhdl:263:85 */
  assign n3088 = n3086 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:263:44 */
  assign n3089 = n3075 & n3088;
  /*# engine.vhdl:264:36 */
  assign n3090 = n2670[37]; // extract
  /*# engine.vhdl:265:56 */
  assign n3091 = r[101:70]; // extract
  /*# engine.vhdl:265:61 */
  assign n3092 = {25'b0, n3043};  // uext
  /*# engine.vhdl:265:42 */
  assign n3093 = n3091 >> n3092;
  /*# engine.vhdl:265:90 */
  assign n3094 = {26'b0, n3043};  // uext
  /*# engine.vhdl:265:90 */
  assign n3096 = 32'b00000000000000000000000000100000 - n3094;
  /*# engine.vhdl:265:87 */
  assign n3097 = n3096[30:0];  // trunc
  /*# engine.vhdl:265:69 */
  assign n3098 = n3089 << n3097;
  /*# engine.vhdl:265:66 */
  assign n3099 = n3093 | n3098;
  /*# engine.vhdl:267:55 */
  assign n3100 = r[101:70]; // extract
  /*# engine.vhdl:267:60 */
  assign n3101 = {25'b0, n3043};  // uext
  /*# engine.vhdl:267:42 */
  assign n3102 = n3100 << n3101;
  /*# engine.vhdl:267:65 */
  assign n3103 = n3102 | n3089;
  /*# engine.vhdl:264:29 */
  assign n3104 = n3090 ? n3099 : n3103;
  /*# engine.vhdl:262:25 */
  assign n3105 = n3083 ? n3104 : n3075;
  /*# engine.vhdl:273:37 */
  assign n3107 = r[139:134]; // extract
  /*# engine.vhdl:273:28 */
  assign n3108 = {1'b0, n3107};  // uext
  /*# engine.vhdl:273:49 */
  assign n3110 = {1'b0, n3043};  // uext
  /*# engine.vhdl:273:49 */
  assign n3111 = n3108 + n3110;
  /*# engine.vhdl:273:55 */
  assign n3112 = {24'b0, n3111};  // uext
  /*# engine.vhdl:273:55 */
  assign n3114 = $unsigned(n3112) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:276:44 */
  assign n3116 = r[139:134]; // extract
  /*# engine.vhdl:276:52 */
  assign n3118 = n3116 + n3043;
  /*# engine.vhdl:273:25 */
  assign n3119 = n3114 ? 6'b100000 : n3118;
  /*# engine.vhdl:255:21 */
  assign n3121 = n2788 == 3'b010;
  /*# engine.vhdl:280:43 */
  assign n3122 = instr[4:0]; // extract
  /*# engine.vhdl:280:56 */
  assign n3123 = {26'b0, n3122};  // uext
  /*# engine.vhdl:280:56 */
  assign n3125 = n3123 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:280:35 */
  assign n3127 = n3125 ? 6'b100000 : n3130;
  /*# engine.vhdl:280:79 */
  assign n3128 = instr[4:0]; // extract
  /*# engine.vhdl:280:60 */
  assign n3130 = {1'b0, n3128};  // uext
  /*# engine.vhdl:281:32 */
  assign n3131 = {26'b0, n3127};  // uext
  /*# engine.vhdl:281:32 */
  assign n3133 = $signed(n3131) < $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:282:67 */
  assign n3134 = {25'b0, n3127};  // uext
  /*# engine.vhdl:282:36 */
  assign n3136 = 32'b00000000000000000000000000000001 << n3134;
  /*# engine.vhdl:282:72 */
  assign n3138 = n3136 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:283:36 */
  assign n3139 = n2670[38]; // extract
  /*# engine.vhdl:284:44 */
  assign n3140 = r[133:102]; // extract
  /*# engine.vhdl:284:48 */
  assign n3141 = n3140 & n3138;
  /*# engine.vhdl:285:56 */
  assign n3142 = r[133:102]; // extract
  /*# engine.vhdl:285:61 */
  assign n3143 = {25'b0, n3127};  // uext
  /*# engine.vhdl:285:42 */
  assign n3144 = n3142 >> n3143;
  /*# engine.vhdl:287:56 */
  assign n3145 = r[133:102]; // extract
  /*# engine.vhdl:287:64 */
  assign n3146 = {26'b0, n3127};  // uext
  /*# engine.vhdl:287:64 */
  assign n3148 = 32'b00000000000000000000000000100000 - n3146;
  /*# engine.vhdl:287:61 */
  assign n3149 = n3148[30:0];  // trunc
  /*# engine.vhdl:287:42 */
  assign n3150 = n3145 >> n3149;
  /*# engine.vhdl:287:71 */
  assign n3151 = n3150 & n3138;
  /*# engine.vhdl:288:55 */
  assign n3152 = r[133:102]; // extract
  /*# engine.vhdl:288:60 */
  assign n3153 = {25'b0, n3127};  // uext
  /*# engine.vhdl:288:42 */
  assign n3154 = n3152 << n3153;
  /*# engine.vhdl:283:29 */
  assign n3155 = n3139 ? n3144 : n3154;
  /*# engine.vhdl:283:29 */
  assign n3156 = n3139 ? n3141 : n3151;
  /*# engine.vhdl:291:40 */
  assign n3157 = r[133:102]; // extract
  /*# engine.vhdl:281:25 */
  assign n3159 = n3133 ? n3155 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:281:25 */
  assign n3160 = n3133 ? n3156 : n3157;
  /*# engine.vhdl:295:37 */
  assign n3162 = r[145:140]; // extract
  /*# engine.vhdl:295:28 */
  assign n3163 = {1'b0, n3162};  // uext
  /*# engine.vhdl:295:49 */
  assign n3165 = {1'b0, n3127};  // uext
  /*# engine.vhdl:295:49 */
  assign n3166 = n3163 + n3165;
  /*# engine.vhdl:295:55 */
  assign n3167 = {24'b0, n3166};  // uext
  /*# engine.vhdl:295:55 */
  assign n3169 = $unsigned(n3167) > $unsigned(31'b0000000000000000000000000100000);
  /*# engine.vhdl:298:44 */
  assign n3171 = r[145:140]; // extract
  /*# engine.vhdl:298:52 */
  assign n3173 = n3171 + n3127;
  /*# engine.vhdl:295:25 */
  assign n3174 = n3169 ? 6'b100000 : n3173;
  /*# engine.vhdl:300:44 */
  assign n3175 = instr[8:6]; // extract
  /*# engine.vhdl:300:30 */
  assign n3176 = {28'b0, n3175};  // uext
  /*# engine.vhdl:301:54 */
  assign n3178 = n2670[9:5]; // extract
  /*# engine.vhdl:301:64 */
  assign n3179 = {25'b0, n3127};  // uext
  /*# engine.vhdl:78:18 */
  assign n3190 = {1'b0, n3179};  // uext
  /*# engine.vhdl:78:18 */
  assign n3192 = $signed(n3190) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3193 = {1'b0, n3179};  // uext
  /*# engine.vhdl:80:21 */
  assign n3195 = $signed(n3193) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3197 = 32'b00000000000000000000000000000001 << n3179;
  /*# engine.vhdl:81:56 */
  assign n3199 = n3197 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3201 = n3195 ? n3199 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3203 = n3192 ? 32'b11111111111111111111111111111111 : n3201;
  /*# engine.vhdl:84:35 */
  assign n3205 = {26'b0, n3178};  // uext
  /*# engine.vhdl:78:18 */
  assign n3214 = {1'b0, n3179};  // uext
  /*# engine.vhdl:78:18 */
  assign n3216 = $signed(n3214) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3217 = {1'b0, n3179};  // uext
  /*# engine.vhdl:80:21 */
  assign n3219 = $signed(n3217) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3221 = 32'b00000000000000000000000000000001 << n3179;
  /*# engine.vhdl:81:56 */
  assign n3223 = n3221 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3225 = n3219 ? n3223 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3227 = n3216 ? 32'b11111111111111111111111111111111 : n3225;
  /*# engine.vhdl:86:30 */
  assign n3229 = n3160 & n3227;
  /*# engine.vhdl:86:37 */
  assign n3230 = {26'b0, n3178};  // uext
  /*# engine.vhdl:139:26 */
  assign n3233 = n2906 | n4286;
  /*# engine.vhdl:140:31 */
  assign n3234 = ~n4286;
  /*# engine.vhdl:140:27 */
  assign n3235 = n2908 & n3234;
  /*# engine.vhdl:140:39 */
  assign n3236 = n3235 | n4291;
  /*# engine.vhdl:301:29 */
  assign n3238 = n3176 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:302:29 */
  assign n3240 = n3176 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:303:29 */
  assign n3242 = n3176 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:304:54 */
  assign n3244 = n2670[9:5]; // extract
  /*# engine.vhdl:304:64 */
  assign n3245 = {25'b0, n3127};  // uext
  /*# engine.vhdl:78:18 */
  assign n3256 = {1'b0, n3245};  // uext
  /*# engine.vhdl:78:18 */
  assign n3258 = $signed(n3256) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3259 = {1'b0, n3245};  // uext
  /*# engine.vhdl:80:21 */
  assign n3261 = $signed(n3259) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3263 = 32'b00000000000000000000000000000001 << n3245;
  /*# engine.vhdl:81:56 */
  assign n3265 = n3263 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3267 = n3261 ? n3265 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3269 = n3258 ? 32'b11111111111111111111111111111111 : n3267;
  /*# engine.vhdl:84:35 */
  assign n3271 = {26'b0, n3244};  // uext
  /*# engine.vhdl:78:18 */
  assign n3280 = {1'b0, n3245};  // uext
  /*# engine.vhdl:78:18 */
  assign n3282 = $signed(n3280) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3283 = {1'b0, n3245};  // uext
  /*# engine.vhdl:80:21 */
  assign n3285 = $signed(n3283) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3287 = 32'b00000000000000000000000000000001 << n3245;
  /*# engine.vhdl:81:56 */
  assign n3289 = n3287 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3291 = n3285 ? n3289 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3293 = n3282 ? 32'b11111111111111111111111111111111 : n3291;
  /*# engine.vhdl:86:30 */
  assign n3295 = n3160 & n3293;
  /*# engine.vhdl:86:37 */
  assign n3296 = {26'b0, n3244};  // uext
  /*# engine.vhdl:136:26 */
  assign n3300 = 32'b00000000000000000000000000000000 | n4296;
  /*# engine.vhdl:137:31 */
  assign n3301 = ~n4296;
  /*# engine.vhdl:137:27 */
  assign n3303 = 32'b00000000000000000000000000000000 & n3301;
  /*# engine.vhdl:137:39 */
  assign n3304 = n3303 | n4301;
  /*# engine.vhdl:304:29 */
  assign n3306 = n3176 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:305:51 */
  assign n3307 = n3160[5:0]; // extract
  /*# engine.vhdl:305:29 */
  assign n3309 = n3176 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:306:29 */
  assign n3311 = n3176 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:307:29 */
  assign n3314 = n3176 == 31'b0000000000000000000000000000111;
  /*# engine.vhdl:300:25 */
  assign n3315 = {n3314, n3311, n3309, n3306, n3242, n3240, n3238};
  /*# engine.vhdl:97:18 */
  assign n3316 = r[37:6]; // extract
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3317 = n3316;
      7'b0100000: n3317 = n3316;
      7'b0010000: n3317 = n3316;
      7'b0001000: n3317 = n3316;
      7'b0000100: n3317 = n3316;
      7'b0000010: n3317 = n3160;
      7'b0000001: n3317 = n3316;
      default: n3317 = n3316;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3318 = r[69:38]; // extract
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3319 = n3318;
      7'b0100000: n3319 = n3318;
      7'b0010000: n3319 = n3318;
      7'b0001000: n3319 = n3318;
      7'b0000100: n3319 = n3160;
      7'b0000010: n3319 = n3318;
      7'b0000001: n3319 = n3318;
      default: n3319 = n3318;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3320 = r[101:70]; // extract
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3321 = n3160;
      7'b0100000: n3321 = n3320;
      7'b0010000: n3321 = n3320;
      7'b0001000: n3321 = n3320;
      7'b0000100: n3321 = n3320;
      7'b0000010: n3321 = n3320;
      7'b0000001: n3321 = n3320;
      default: n3321 = n3320;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3322 = r[139:134]; // extract
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3323 = n3127;
      7'b0100000: n3323 = n3322;
      7'b0010000: n3323 = n3322;
      7'b0001000: n3323 = n3322;
      7'b0000100: n3323 = n3322;
      7'b0000010: n3323 = n3322;
      7'b0000001: n3323 = n3322;
      default: n3323 = n3322;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3324 = r[177:146]; // extract
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3325 = n3324;
      7'b0100000: n3325 = n3160;
      7'b0010000: n3325 = n3324;
      7'b0001000: n3325 = n3324;
      7'b0000100: n3325 = n3324;
      7'b0000010: n3325 = n3324;
      7'b0000001: n3325 = n3324;
      default: n3325 = n3324;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3326 = n2912;
      7'b0100000: n3326 = n2912;
      7'b0010000: n3326 = n3307;
      7'b0001000: n3326 = n2912;
      7'b0000100: n3326 = n2912;
      7'b0000010: n3326 = n2912;
      7'b0000001: n3326 = n2912;
      default: n3326 = n2912;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3329 = 1'b0;
      7'b0100000: n3329 = 1'b0;
      7'b0010000: n3329 = 1'b1;
      7'b0001000: n3329 = 1'b0;
      7'b0000100: n3329 = 1'b0;
      7'b0000010: n3329 = 1'b0;
      7'b0000001: n3329 = 1'b0;
      default: n3329 = 1'b0;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3330 = n2906;
      7'b0100000: n3330 = n2906;
      7'b0010000: n3330 = n2906;
      7'b0001000: n3330 = n2906;
      7'b0000100: n3330 = n2906;
      7'b0000010: n3330 = n2906;
      7'b0000001: n3330 = n3233;
      default: n3330 = n2906;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3331 = n2908;
      7'b0100000: n3331 = n2908;
      7'b0010000: n3331 = n2908;
      7'b0001000: n3331 = n2908;
      7'b0000100: n3331 = n2908;
      7'b0000010: n3331 = n2908;
      7'b0000001: n3331 = n3236;
      default: n3331 = n2908;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3333 = 32'b00000000000000000000000000000000;
      7'b0100000: n3333 = 32'b00000000000000000000000000000000;
      7'b0010000: n3333 = 32'b00000000000000000000000000000000;
      7'b0001000: n3333 = n3300;
      7'b0000100: n3333 = 32'b00000000000000000000000000000000;
      7'b0000010: n3333 = 32'b00000000000000000000000000000000;
      7'b0000001: n3333 = 32'b00000000000000000000000000000000;
      default: n3333 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:300:25 */
  always @*
    case (n3315)
      7'b1000000: n3335 = 32'b00000000000000000000000000000000;
      7'b0100000: n3335 = 32'b00000000000000000000000000000000;
      7'b0010000: n3335 = 32'b00000000000000000000000000000000;
      7'b0001000: n3335 = n3304;
      7'b0000100: n3335 = 32'b00000000000000000000000000000000;
      7'b0000010: n3335 = 32'b00000000000000000000000000000000;
      7'b0000001: n3335 = 32'b00000000000000000000000000000000;
      default: n3335 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:279:21 */
  assign n3337 = n2788 == 3'b011;
  /*# engine.vhdl:312:44 */
  assign n3338 = instr[8:7]; // extract
  /*# engine.vhdl:312:30 */
  assign n3339 = {29'b0, n3338};  // uext
  /*# engine.vhdl:314:44 */
  assign n3340 = instr[6]; // extract
  /*# engine.vhdl:314:60 */
  assign n3341 = r[139:134]; // extract
  /*# engine.vhdl:314:74 */
  assign n3342 = n2670[57:52]; // extract
  /*# engine.vhdl:314:68 */
  assign n3343 = $unsigned(n3341) < $unsigned(n3342);
  /*# engine.vhdl:314:54 */
  assign n3344 = n3343 & n3340;
  /*# engine.vhdl:314:36 */
  assign n3345 = ~n3344;
  /*# engine.vhdl:315:42 */
  assign n3346 = r[582:580]; // extract
  /*# engine.vhdl:315:47 */
  assign n3347 = {28'b0, n3346};  // uext
  /*# engine.vhdl:315:47 */
  assign n3349 = $unsigned(n3347) >= $unsigned(31'b0000000000000000000000000000100);
  /*# engine.vhdl:316:47 */
  assign n3350 = instr[5]; // extract
  /*# engine.vhdl:97:18 */
  assign n3354 = r[101:70]; // extract
  /*# engine.vhdl:316:41 */
  assign n3355 = n3350 ? n3354 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:97:18 */
  assign n3356 = r[139:134]; // extract
  /*# engine.vhdl:316:41 */
  assign n3357 = n3350 ? n3356 : 6'b000000;
  /*# engine.vhdl:97:18 */
  assign n3358 = r[242]; // extract
  /*# engine.vhdl:316:41 */
  assign n3359 = n3350 ? n3358 : 1'b1;
  /*# engine.vhdl:316:41 */
  assign n3362 = n3350 ? 1'b1 : 1'b0;
  /*# engine.vhdl:325:53 */
  assign n3363 = r[101:70]; // extract
  /*# engine.vhdl:315:37 */
  assign n3366 = n3349 ? n3355 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:315:37 */
  assign n3367 = n3349 ? n3357 : 6'b000000;
  /*# engine.vhdl:97:18 */
  assign n3368 = r[242]; // extract
  /*# engine.vhdl:314:33 */
  assign n3369 = n3382 ? n3359 : n3368;
  /*# engine.vhdl:315:37 */
  assign n3371 = n3349 ? n3362 : 1'b0;
  /*# engine.vhdl:315:37 */
  assign n3374 = n3349 ? 1'b0 : 1'b1;
  /*# engine.vhdl:315:37 */
  assign n3376 = n3349 ? 32'b00000000000000000000000000000000 : n3363;
  /*# engine.vhdl:97:18 */
  assign n3377 = r[101:70]; // extract
  /*# engine.vhdl:314:33 */
  assign n3378 = n3345 ? n3366 : n3377;
  /*# engine.vhdl:97:18 */
  assign n3379 = r[139:134]; // extract
  /*# engine.vhdl:314:33 */
  assign n3380 = n3345 ? n3367 : n3379;
  /*# engine.vhdl:314:33 */
  assign n3382 = n3349 & n3345;
  /*# engine.vhdl:314:33 */
  assign n3384 = n3345 ? n3371 : 1'b0;
  /*# engine.vhdl:314:33 */
  assign n3386 = n3345 ? n3374 : 1'b0;
  /*# engine.vhdl:314:33 */
  assign n3388 = n3345 ? n3376 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:313:29 */
  assign n3390 = n3339 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:331:44 */
  assign n3391 = instr[6]; // extract
  /*# engine.vhdl:331:60 */
  assign n3392 = r[145:140]; // extract
  /*# engine.vhdl:331:74 */
  assign n3393 = n2670[63:58]; // extract
  /*# engine.vhdl:331:68 */
  assign n3394 = $unsigned(n3392) < $unsigned(n3393);
  /*# engine.vhdl:331:54 */
  assign n3395 = n3394 & n3391;
  /*# engine.vhdl:331:36 */
  assign n3396 = ~n3395;
  /*# engine.vhdl:332:42 */
  assign n3397 = r[579:577]; // extract
  /*# engine.vhdl:332:47 */
  assign n3398 = {28'b0, n3397};  // uext
  /*# engine.vhdl:332:47 */
  assign n3400 = n3398 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:333:47 */
  assign n3401 = instr[5]; // extract
  /*# engine.vhdl:336:56 */
  assign n3402 = r[37:6]; // extract
  /*# engine.vhdl:97:18 */
  assign n3404 = r[133:102]; // extract
  /*# engine.vhdl:333:41 */
  assign n3405 = n3401 ? n3404 : n3402;
  /*# engine.vhdl:97:18 */
  assign n3406 = r[145:140]; // extract
  /*# engine.vhdl:333:41 */
  assign n3407 = n3401 ? n3406 : 6'b000000;
  /*# engine.vhdl:333:41 */
  assign n3410 = n3401 ? 1'b1 : 1'b0;
  /*# engine.vhdl:341:54 */
  assign n3411 = r[448:417]; // extract
  /*# engine.vhdl:332:37 */
  assign n3413 = n3400 ? n3405 : n3411;
  /*# engine.vhdl:332:37 */
  assign n3414 = n3400 ? n3407 : 6'b000000;
  /*# engine.vhdl:332:37 */
  assign n3416 = n3400 ? n3410 : 1'b0;
  /*# engine.vhdl:332:37 */
  assign n3419 = n3400 ? 1'b0 : 1'b1;
  /*# engine.vhdl:97:18 */
  assign n3420 = r[133:102]; // extract
  /*# engine.vhdl:331:33 */
  assign n3421 = n3396 ? n3413 : n3420;
  /*# engine.vhdl:97:18 */
  assign n3422 = r[145:140]; // extract
  /*# engine.vhdl:331:33 */
  assign n3423 = n3396 ? n3414 : n3422;
  /*# engine.vhdl:331:33 */
  assign n3425 = n3396 ? n3416 : 1'b0;
  /*# engine.vhdl:331:33 */
  assign n3427 = n3396 ? n3419 : 1'b0;
  /*# engine.vhdl:330:29 */
  assign n3429 = n3339 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:346:54 */
  assign n3430 = instr[2:0]; // extract
  /*# engine.vhdl:347:39 */
  assign n3432 = instr[6]; // extract
  /*# engine.vhdl:349:41 */
  assign n3437 = r[247]; // extract
  /*# engine.vhdl:349:50 */
  assign n3438 = ~n3437;
  /*# engine.vhdl:351:43 */
  assign n3443 = instr[5]; // extract
  /*# engine.vhdl:97:18 */
  assign n3445 = r[247]; // extract
  /*# engine.vhdl:351:37 */
  assign n3446 = n3443 ? 1'b1 : n3445;
  /*# engine.vhdl:351:37 */
  assign n3449 = n3443 ? 1'b1 : 1'b0;
  /*# engine.vhdl:357:40 */
  assign n3452 = ~n4372;
  /*# engine.vhdl:97:18 */
  assign n3454 = r[247]; // extract
  /*# engine.vhdl:357:37 */
  assign n3455 = n3452 ? 1'b0 : n3454;
  /*# engine.vhdl:349:33 */
  assign n3456 = n3438 ? n3446 : n3455;
  /*# engine.vhdl:349:33 */
  assign n3457 = n3438 ? n3449 : n4372;
  /*# engine.vhdl:349:33 */
  assign n3459 = n3438 ? n4371 : 8'b00000000;
  /*# engine.vhdl:97:18 */
  assign n3460 = r[247]; // extract
  /*# engine.vhdl:347:33 */
  assign n3461 = n3432 ? n3460 : n3456;
  /*# engine.vhdl:347:33 */
  assign n3463 = n3432 ? 1'b0 : n3457;
  /*# engine.vhdl:347:33 */
  assign n3465 = n3432 ? 8'b00000000 : n3459;
  /*# engine.vhdl:347:33 */
  assign n3467 = n3432 ? n4336 : 8'b00000000;
  /*# engine.vhdl:345:29 */
  assign n3469 = n3339 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:312:25 */
  assign n3470 = {n3469, n3429, n3390};
  /*# engine.vhdl:97:18 */
  assign n3471 = r[101:70]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3472 = n3471;
      3'b010: n3472 = n3471;
      3'b001: n3472 = n3378;
      default: n3472 = n3471;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3473 = r[133:102]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3474 = n3473;
      3'b010: n3474 = n3421;
      3'b001: n3474 = n3473;
      default: n3474 = n3473;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3475 = r[139:134]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3476 = n3475;
      3'b010: n3476 = n3475;
      3'b001: n3476 = n3380;
      default: n3476 = n3475;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3477 = r[145:140]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3478 = n3477;
      3'b010: n3478 = n3423;
      3'b001: n3478 = n3477;
      default: n3478 = n3477;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3479 = r[242]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3480 = n3479;
      3'b010: n3480 = n3479;
      3'b001: n3480 = n3369;
      default: n3480 = n3479;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3481 = r[247]; // extract
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3482 = n3461;
      3'b010: n3482 = n3481;
      3'b001: n3482 = n3481;
      default: n3482 = n3481;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3484 = n3463;
      3'b010: n3484 = n3425;
      3'b001: n3484 = n3384;
      default: n3484 = 1'b0;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3486 = n3465;
      3'b010: n3486 = 8'b00000000;
      3'b001: n3486 = 8'b00000000;
      default: n3486 = 8'b00000000;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3488 = n3467;
      3'b010: n3488 = 8'b00000000;
      3'b001: n3488 = 8'b00000000;
      default: n3488 = 8'b00000000;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3490 = 1'b0;
      3'b010: n3490 = n3427;
      3'b001: n3490 = 1'b0;
      default: n3490 = 1'b0;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3492 = 1'b0;
      3'b010: n3492 = 1'b0;
      3'b001: n3492 = n3386;
      default: n3492 = 1'b0;
    endcase
  /*# engine.vhdl:312:25 */
  always @*
    case (n3470)
      3'b100: n3494 = 32'b00000000000000000000000000000000;
      3'b010: n3494 = 32'b00000000000000000000000000000000;
      3'b001: n3494 = n3388;
      default: n3494 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:311:21 */
  assign n3497 = n2788 == 3'b100;
  /*# engine.vhdl:365:47 */
  assign n3498 = instr[8:6]; // extract
  /*# engine.vhdl:366:47 */
  assign n3500 = instr[5:4]; // extract
  /*# engine.vhdl:367:47 */
  assign n3502 = instr[2:0]; // extract
  /*# engine.vhdl:368:42 */
  assign n3505 = {28'b0, n3502};  // uext
  /*# engine.vhdl:368:55 */
  assign n3506 = r[37:6]; // extract
  /*# engine.vhdl:368:60 */
  assign n3507 = r[69:38]; // extract
  /*# engine.vhdl:368:71 */
  assign n3508 = r[101:70]; // extract
  /*# engine.vhdl:368:78 */
  assign n3509 = r[133:102]; // extract
  /*# engine.vhdl:147:17 */
  assign n3515 = n3505 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:148:17 */
  assign n3517 = n3505 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:149:17 */
  assign n3519 = n3505 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:150:17 */
  assign n3522 = n3505 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:151:17 */
  assign n3524 = n3505 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:152:17 */
  assign n3526 = n3505 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:153:17 */
  assign n3528 = n3505 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:146:13 */
  assign n3529 = {n3528, n3526, n3524, n3522, n3519, n3517, n3515};
  /*# engine.vhdl:146:13 */
  always @*
    case (n3529)
      7'b1000000: n3530 = n3508;
      7'b0100000: n3530 = tb24;
      7'b0010000: n3530 = n2760;
      7'b0001000: n3530 = 32'b00000000000000000000000000000000;
      7'b0000100: n3530 = n3507;
      7'b0000010: n3530 = n3506;
      7'b0000001: n3530 = n4242;
      default: n3530 = n3509;
    endcase
  /*# engine.vhdl:369:33 */
  assign n3531 = {29'b0, n3502};  // uext
  /*# engine.vhdl:369:33 */
  assign n3533 = n3531 == 32'b00000000000000000000000000000100;
  /*# engine.vhdl:369:25 */
  assign n3535 = n3533 ? 1'b0 : n2759;
  /*# engine.vhdl:373:84 */
  assign n3536 = n2670[9:5]; // extract
  /*# engine.vhdl:373:69 */
  assign n3537 = {26'b0, n3536};  // uext
  /*# engine.vhdl:373:29 */
  assign n3540 = n3498 == 3'b000;
  /*# engine.vhdl:374:48 */
  assign n3541 = r[37:6]; // extract
  /*# engine.vhdl:374:29 */
  assign n3543 = n3498 == 3'b001;
  /*# engine.vhdl:375:48 */
  assign n3544 = r[69:38]; // extract
  /*# engine.vhdl:375:29 */
  assign n3546 = n3498 == 3'b010;
  /*# engine.vhdl:376:48 */
  assign n3547 = r[177:146]; // extract
  /*# engine.vhdl:376:29 */
  assign n3549 = n3498 == 3'b011;
  /*# engine.vhdl:377:55 */
  assign n3550 = r[5:0]; // extract
  /*# engine.vhdl:377:46 */
  assign n3551 = {26'b0, n3550};  // uext
  /*# engine.vhdl:377:29 */
  assign n3553 = n3498 == 3'b100;
  /*# engine.vhdl:378:48 */
  assign n3554 = r[101:70]; // extract
  /*# engine.vhdl:378:29 */
  assign n3556 = n3498 == 3'b101;
  /*# engine.vhdl:379:48 */
  assign n3557 = r[133:102]; // extract
  /*# engine.vhdl:379:29 */
  assign n3559 = n3498 == 3'b110;
  /*# engine.vhdl:380:53 */
  assign n3560 = r[209:178]; // extract
  /*# engine.vhdl:372:25 */
  assign n3561 = {n3559, n3556, n3553, n3549, n3546, n3543, n3540};
  /*# engine.vhdl:372:25 */
  always @*
    case (n3561)
      7'b1000000: n3562 = n3557;
      7'b0100000: n3562 = n3554;
      7'b0010000: n3562 = n3551;
      7'b0001000: n3562 = n3547;
      7'b0000100: n3562 = n3544;
      7'b0000010: n3562 = n3541;
      7'b0000001: n3562 = n4377;
      default: n3562 = n3560;
    endcase
  /*# engine.vhdl:383:29 */
  assign n3564 = n3500 == 2'b00;
  /*# engine.vhdl:384:46 */
  assign n3565 = ~n3530;
  /*# engine.vhdl:384:29 */
  assign n3567 = n3500 == 2'b01;
  /*# engine.vhdl:385:50 */
  assign n3568 = n3562 + n3530;
  /*# engine.vhdl:385:29 */
  assign n3570 = n3500 == 2'b10;
  /*# engine.vhdl:387:44 */
  assign n3571 = n3562 - n3530;
  /*# engine.vhdl:388:53 */
  assign n3572 = $unsigned(n3562) < $unsigned(n3530);
  /*# engine.vhdl:388:44 */
  assign n3574 = n3572 ? 1'b1 : 1'b0;
  /*# engine.vhdl:382:25 */
  assign n3576 = {n3570, n3567, n3564};
  /*# engine.vhdl:97:18 */
  assign n3577 = r[242]; // extract
  /*# engine.vhdl:382:25 */
  always @*
    case (n3576)
      3'b100: n3578 = n3577;
      3'b010: n3578 = n3577;
      3'b001: n3578 = n3577;
      default: n3578 = n3574;
    endcase
  /*# engine.vhdl:382:25 */
  always @*
    case (n3576)
      3'b100: n3579 = n3568;
      3'b010: n3579 = n3565;
      3'b001: n3579 = n3530;
      default: n3579 = n3571;
    endcase
  /*# engine.vhdl:391:54 */
  assign n3581 = n2670[9:5]; // extract
  /*# engine.vhdl:391:79 */
  assign n3582 = n2670[30:25]; // extract
  /*# engine.vhdl:391:64 */
  assign n3583 = {25'b0, n3582};  // uext
  /*# engine.vhdl:78:18 */
  assign n3594 = {1'b0, n3583};  // uext
  /*# engine.vhdl:78:18 */
  assign n3596 = $signed(n3594) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3597 = {1'b0, n3583};  // uext
  /*# engine.vhdl:80:21 */
  assign n3599 = $signed(n3597) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3601 = 32'b00000000000000000000000000000001 << n3583;
  /*# engine.vhdl:81:56 */
  assign n3603 = n3601 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3605 = n3599 ? n3603 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3607 = n3596 ? 32'b11111111111111111111111111111111 : n3605;
  /*# engine.vhdl:84:35 */
  assign n3609 = {26'b0, n3581};  // uext
  /*# engine.vhdl:78:18 */
  assign n3618 = {1'b0, n3583};  // uext
  /*# engine.vhdl:78:18 */
  assign n3620 = $signed(n3618) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3621 = {1'b0, n3583};  // uext
  /*# engine.vhdl:80:21 */
  assign n3623 = $signed(n3621) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3625 = 32'b00000000000000000000000000000001 << n3583;
  /*# engine.vhdl:81:56 */
  assign n3627 = n3625 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3629 = n3623 ? n3627 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3631 = n3620 ? 32'b11111111111111111111111111111111 : n3629;
  /*# engine.vhdl:86:30 */
  assign n3633 = n3579 & n3631;
  /*# engine.vhdl:86:37 */
  assign n3634 = {26'b0, n3581};  // uext
  /*# engine.vhdl:139:26 */
  assign n3637 = n2906 | n4382;
  /*# engine.vhdl:140:31 */
  assign n3638 = ~n4382;
  /*# engine.vhdl:140:27 */
  assign n3639 = n2908 & n3638;
  /*# engine.vhdl:140:39 */
  assign n3640 = n3639 | n4387;
  /*# engine.vhdl:391:29 */
  assign n3642 = n3498 == 3'b000;
  /*# engine.vhdl:392:29 */
  assign n3644 = n3498 == 3'b001;
  /*# engine.vhdl:393:29 */
  assign n3646 = n3498 == 3'b010;
  /*# engine.vhdl:394:29 */
  assign n3648 = n3498 == 3'b011;
  /*# engine.vhdl:395:49 */
  assign n3649 = n3579[5:0]; // extract
  /*# engine.vhdl:395:29 */
  assign n3651 = n3498 == 3'b100;
  /*# engine.vhdl:396:29 */
  assign n3654 = n3498 == 3'b101;
  /*# engine.vhdl:397:29 */
  assign n3657 = n3498 == 3'b110;
  /*# engine.vhdl:390:25 */
  assign n3659 = {n3657, n3654, n3651, n3648, n3646, n3644, n3642};
  /*# engine.vhdl:97:18 */
  assign n3660 = r[37:6]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3661 = n3660;
      7'b0100000: n3661 = n3660;
      7'b0010000: n3661 = n3660;
      7'b0001000: n3661 = n3660;
      7'b0000100: n3661 = n3660;
      7'b0000010: n3661 = n3579;
      7'b0000001: n3661 = n3660;
      default: n3661 = n3660;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3662 = r[69:38]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3663 = n3662;
      7'b0100000: n3663 = n3662;
      7'b0010000: n3663 = n3662;
      7'b0001000: n3663 = n3662;
      7'b0000100: n3663 = n3579;
      7'b0000010: n3663 = n3662;
      7'b0000001: n3663 = n3662;
      default: n3663 = n3662;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3664 = r[101:70]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3665 = n3664;
      7'b0100000: n3665 = n3579;
      7'b0010000: n3665 = n3664;
      7'b0001000: n3665 = n3664;
      7'b0000100: n3665 = n3664;
      7'b0000010: n3665 = n3664;
      7'b0000001: n3665 = n3664;
      default: n3665 = n3664;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3666 = r[133:102]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3667 = n3579;
      7'b0100000: n3667 = n3666;
      7'b0010000: n3667 = n3666;
      7'b0001000: n3667 = n3666;
      7'b0000100: n3667 = n3666;
      7'b0000010: n3667 = n3666;
      7'b0000001: n3667 = n3666;
      default: n3667 = n3666;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3668 = r[139:134]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3669 = n3668;
      7'b0100000: n3669 = 6'b000000;
      7'b0010000: n3669 = n3668;
      7'b0001000: n3669 = n3668;
      7'b0000100: n3669 = n3668;
      7'b0000010: n3669 = n3668;
      7'b0000001: n3669 = n3668;
      default: n3669 = n3668;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3670 = r[145:140]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3671 = 6'b000000;
      7'b0100000: n3671 = n3670;
      7'b0010000: n3671 = n3670;
      7'b0001000: n3671 = n3670;
      7'b0000100: n3671 = n3670;
      7'b0000010: n3671 = n3670;
      7'b0000001: n3671 = n3670;
      default: n3671 = n3670;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3672 = r[177:146]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3673 = n3672;
      7'b0100000: n3673 = n3672;
      7'b0010000: n3673 = n3672;
      7'b0001000: n3673 = n3579;
      7'b0000100: n3673 = n3672;
      7'b0000010: n3673 = n3672;
      7'b0000001: n3673 = n3672;
      default: n3673 = n3672;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3674 = r[209:178]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3675 = n3674;
      7'b0100000: n3675 = n3674;
      7'b0010000: n3675 = n3674;
      7'b0001000: n3675 = n3674;
      7'b0000100: n3675 = n3674;
      7'b0000010: n3675 = n3674;
      7'b0000001: n3675 = n3674;
      default: n3675 = n3579;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3676 = r[241:210]; // extract
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3677 = n3676;
      7'b0100000: n3677 = n3676;
      7'b0010000: n3677 = n3676;
      7'b0001000: n3677 = n3676;
      7'b0000100: n3677 = n3676;
      7'b0000010: n3677 = n3676;
      7'b0000001: n3677 = n3676;
      default: n3677 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3678 = n2912;
      7'b0100000: n3678 = n2912;
      7'b0010000: n3678 = n3649;
      7'b0001000: n3678 = n2912;
      7'b0000100: n3678 = n2912;
      7'b0000010: n3678 = n2912;
      7'b0000001: n3678 = n2912;
      default: n3678 = n2912;
    endcase
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3681 = 1'b0;
      7'b0100000: n3681 = 1'b0;
      7'b0010000: n3681 = 1'b1;
      7'b0001000: n3681 = 1'b0;
      7'b0000100: n3681 = 1'b0;
      7'b0000010: n3681 = 1'b0;
      7'b0000001: n3681 = 1'b0;
      default: n3681 = 1'b0;
    endcase
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3682 = n2906;
      7'b0100000: n3682 = n2906;
      7'b0010000: n3682 = n2906;
      7'b0001000: n3682 = n2906;
      7'b0000100: n3682 = n2906;
      7'b0000010: n3682 = n2906;
      7'b0000001: n3682 = n3637;
      default: n3682 = n2906;
    endcase
  /*# engine.vhdl:390:25 */
  always @*
    case (n3659)
      7'b1000000: n3683 = n2908;
      7'b0100000: n3683 = n2908;
      7'b0010000: n3683 = n2908;
      7'b0001000: n3683 = n2908;
      7'b0000100: n3683 = n2908;
      7'b0000010: n3683 = n2908;
      7'b0000001: n3683 = n3640;
      default: n3683 = n2908;
    endcase
  /*# engine.vhdl:364:21 */
  assign n3685 = n2788 == 3'b101;
  /*# engine.vhdl:402:42 */
  assign n3686 = instr[5:0]; // extract
  /*# engine.vhdl:402:32 */
  assign n3687 = {26'b0, n3686};  // uext
  /*# engine.vhdl:403:44 */
  assign n3688 = instr[8:6]; // extract
  /*# engine.vhdl:403:30 */
  assign n3689 = {28'b0, n3688};  // uext
  /*# engine.vhdl:404:54 */
  assign n3691 = n2670[14:10]; // extract
  /*# engine.vhdl:404:79 */
  assign n3692 = n2670[33:31]; // extract
  /*# engine.vhdl:404:64 */
  assign n3693 = {28'b0, n3692};  // uext
  /*# engine.vhdl:78:18 */
  assign n3704 = {1'b0, n3693};  // uext
  /*# engine.vhdl:78:18 */
  assign n3706 = $signed(n3704) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3707 = {1'b0, n3693};  // uext
  /*# engine.vhdl:80:21 */
  assign n3709 = $signed(n3707) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3711 = 32'b00000000000000000000000000000001 << n3693;
  /*# engine.vhdl:81:56 */
  assign n3713 = n3711 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3715 = n3709 ? n3713 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3717 = n3706 ? 32'b11111111111111111111111111111111 : n3715;
  /*# engine.vhdl:84:35 */
  assign n3719 = {26'b0, n3691};  // uext
  /*# engine.vhdl:78:18 */
  assign n3728 = {1'b0, n3693};  // uext
  /*# engine.vhdl:78:18 */
  assign n3730 = $signed(n3728) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3731 = {1'b0, n3693};  // uext
  /*# engine.vhdl:80:21 */
  assign n3733 = $signed(n3731) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3735 = 32'b00000000000000000000000000000001 << n3693;
  /*# engine.vhdl:81:56 */
  assign n3737 = n3735 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3739 = n3733 ? n3737 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3741 = n3730 ? 32'b11111111111111111111111111111111 : n3739;
  /*# engine.vhdl:86:30 */
  assign n3743 = n3687 & n3741;
  /*# engine.vhdl:86:37 */
  assign n3744 = {26'b0, n3691};  // uext
  /*# engine.vhdl:139:26 */
  assign n3747 = n2906 | n4392;
  /*# engine.vhdl:140:31 */
  assign n3748 = ~n4392;
  /*# engine.vhdl:140:27 */
  assign n3749 = n2908 & n3748;
  /*# engine.vhdl:140:39 */
  assign n3750 = n3749 | n4397;
  /*# engine.vhdl:404:29 */
  assign n3752 = n3689 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:405:29 */
  assign n3754 = n3689 == 31'b0000000000000000000000000000001;
  /*# engine.vhdl:406:29 */
  assign n3756 = n3689 == 31'b0000000000000000000000000000010;
  /*# engine.vhdl:407:54 */
  assign n3758 = n2670[14:10]; // extract
  /*# engine.vhdl:407:79 */
  assign n3759 = n2670[33:31]; // extract
  /*# engine.vhdl:407:64 */
  assign n3760 = {28'b0, n3759};  // uext
  /*# engine.vhdl:78:18 */
  assign n3771 = {1'b0, n3760};  // uext
  /*# engine.vhdl:78:18 */
  assign n3773 = $signed(n3771) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3774 = {1'b0, n3760};  // uext
  /*# engine.vhdl:80:21 */
  assign n3776 = $signed(n3774) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3778 = 32'b00000000000000000000000000000001 << n3760;
  /*# engine.vhdl:81:56 */
  assign n3780 = n3778 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3782 = n3776 ? n3780 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3784 = n3773 ? 32'b11111111111111111111111111111111 : n3782;
  /*# engine.vhdl:84:35 */
  assign n3786 = {26'b0, n3758};  // uext
  /*# engine.vhdl:78:18 */
  assign n3795 = {1'b0, n3760};  // uext
  /*# engine.vhdl:78:18 */
  assign n3797 = $signed(n3795) >= $signed(32'b00000000000000000000000000100000);
  /*# engine.vhdl:80:21 */
  assign n3798 = {1'b0, n3760};  // uext
  /*# engine.vhdl:80:21 */
  assign n3800 = $signed(n3798) > $signed(32'b00000000000000000000000000000000);
  /*# engine.vhdl:81:18 */
  assign n3802 = 32'b00000000000000000000000000000001 << n3760;
  /*# engine.vhdl:81:56 */
  assign n3804 = n3802 - 32'b00000000000000000000000000000001;
  /*# engine.vhdl:80:9 */
  assign n3806 = n3800 ? n3804 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:78:9 */
  assign n3808 = n3797 ? 32'b11111111111111111111111111111111 : n3806;
  /*# engine.vhdl:86:30 */
  assign n3810 = n3687 & n3808;
  /*# engine.vhdl:86:37 */
  assign n3811 = {26'b0, n3758};  // uext
  /*# engine.vhdl:136:26 */
  assign n3815 = 32'b00000000000000000000000000000000 | n4402;
  /*# engine.vhdl:137:31 */
  assign n3816 = ~n4402;
  /*# engine.vhdl:137:27 */
  assign n3818 = 32'b00000000000000000000000000000000 & n3816;
  /*# engine.vhdl:137:39 */
  assign n3819 = n3818 | n4407;
  /*# engine.vhdl:407:29 */
  assign n3821 = n3689 == 31'b0000000000000000000000000000011;
  /*# engine.vhdl:408:29 */
  assign n3824 = n3689 == 31'b0000000000000000000000000000100;
  /*# engine.vhdl:409:53 */
  assign n3825 = instr[5:0]; // extract
  /*# engine.vhdl:409:29 */
  assign n3828 = n3689 == 31'b0000000000000000000000000000101;
  /*# engine.vhdl:410:69 */
  assign n3829 = instr[1:0]; // extract
  /*# engine.vhdl:410:29 */
  assign n3832 = n3689 == 31'b0000000000000000000000000000110;
  /*# engine.vhdl:411:54 */
  assign n3833 = instr[0]; // extract
  /*# engine.vhdl:403:25 */
  assign n3834 = {n3832, n3828, n3824, n3821, n3756, n3754, n3752};
  /*# engine.vhdl:97:18 */
  assign n3835 = r[37:6]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3836 = n3835;
      7'b0100000: n3836 = n3835;
      7'b0010000: n3836 = n3835;
      7'b0001000: n3836 = n3835;
      7'b0000100: n3836 = n3835;
      7'b0000010: n3836 = n3687;
      7'b0000001: n3836 = n3835;
      default: n3836 = n3835;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3837 = r[69:38]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3838 = n3837;
      7'b0100000: n3838 = n3837;
      7'b0010000: n3838 = n3837;
      7'b0001000: n3838 = n3837;
      7'b0000100: n3838 = n3687;
      7'b0000010: n3838 = n3837;
      7'b0000001: n3838 = n3837;
      default: n3838 = n3837;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3839 = r[209:178]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3840 = n3839;
      7'b0100000: n3840 = n3839;
      7'b0010000: n3840 = n3687;
      7'b0001000: n3840 = n3839;
      7'b0000100: n3840 = n3839;
      7'b0000010: n3840 = n3839;
      7'b0000001: n3840 = n3839;
      default: n3840 = n3839;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3841 = r[241:210]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3842 = n3841;
      7'b0100000: n3842 = n3841;
      7'b0010000: n3842 = 32'b00000000000000000000000000000000;
      7'b0001000: n3842 = n3841;
      7'b0000100: n3842 = n3841;
      7'b0000010: n3842 = n3841;
      7'b0000001: n3842 = n3841;
      default: n3842 = n3841;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3843 = r[242]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3844 = n3843;
      7'b0100000: n3844 = n3843;
      7'b0010000: n3844 = n3843;
      7'b0001000: n3844 = n3843;
      7'b0000100: n3844 = n3843;
      7'b0000010: n3844 = n3843;
      7'b0000001: n3844 = n3843;
      default: n3844 = n3833;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3845 = r[285:280]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3846 = n3845;
      7'b0100000: n3846 = n3825;
      7'b0010000: n3846 = n3845;
      7'b0001000: n3846 = n3845;
      7'b0000100: n3846 = n3845;
      7'b0000010: n3846 = n3845;
      7'b0000001: n3846 = n3845;
      default: n3846 = n3845;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3847 = r[287:286]; // extract
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3848 = n3829;
      7'b0100000: n3848 = n3847;
      7'b0010000: n3848 = n3847;
      7'b0001000: n3848 = n3847;
      7'b0000100: n3848 = n3847;
      7'b0000010: n3848 = n3847;
      7'b0000001: n3848 = n3847;
      default: n3848 = n3847;
    endcase
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3849 = 1'b0;
      7'b0100000: n3849 = 1'b0;
      7'b0010000: n3849 = n2759;
      7'b0001000: n3849 = n2759;
      7'b0000100: n3849 = n2759;
      7'b0000010: n3849 = n2759;
      7'b0000001: n3849 = n2759;
      default: n3849 = n2759;
    endcase
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3850 = n2906;
      7'b0100000: n3850 = n2906;
      7'b0010000: n3850 = n2906;
      7'b0001000: n3850 = n2906;
      7'b0000100: n3850 = n2906;
      7'b0000010: n3850 = n2906;
      7'b0000001: n3850 = n3747;
      default: n3850 = n2906;
    endcase
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3851 = n2908;
      7'b0100000: n3851 = n2908;
      7'b0010000: n3851 = n2908;
      7'b0001000: n3851 = n2908;
      7'b0000100: n3851 = n2908;
      7'b0000010: n3851 = n2908;
      7'b0000001: n3851 = n3750;
      default: n3851 = n2908;
    endcase
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3853 = 32'b00000000000000000000000000000000;
      7'b0100000: n3853 = 32'b00000000000000000000000000000000;
      7'b0010000: n3853 = 32'b00000000000000000000000000000000;
      7'b0001000: n3853 = n3815;
      7'b0000100: n3853 = 32'b00000000000000000000000000000000;
      7'b0000010: n3853 = 32'b00000000000000000000000000000000;
      7'b0000001: n3853 = 32'b00000000000000000000000000000000;
      default: n3853 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:403:25 */
  always @*
    case (n3834)
      7'b1000000: n3855 = 32'b00000000000000000000000000000000;
      7'b0100000: n3855 = 32'b00000000000000000000000000000000;
      7'b0010000: n3855 = 32'b00000000000000000000000000000000;
      7'b0001000: n3855 = n3819;
      7'b0000100: n3855 = 32'b00000000000000000000000000000000;
      7'b0000010: n3855 = 32'b00000000000000000000000000000000;
      7'b0000001: n3855 = 32'b00000000000000000000000000000000;
      default: n3855 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:401:21 */
  assign n3857 = n2788 == 3'b110;
  /*# engine.vhdl:415:31 */
  assign n3858 = instr[8:6]; // extract
  /*# engine.vhdl:415:44 */
  assign n3859 = {28'b0, n3858};  // uext
  /*# engine.vhdl:415:44 */
  assign n3861 = n3859 == 31'b0000000000000000000000000000000;
  /*# engine.vhdl:417:48 */
  assign n3862 = instr[0]; // extract
  /*# engine.vhdl:417:38 */
  assign n3894 = {n3862, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
  /*# engine.vhdl:415:25 */
  assign n3895 = n3861 ? n3894 : n2781;
  /*# engine.vhdl:217:17 */
  assign n3896 = {n3857, n3685, n3497, n3337, n3121, n3037, n2967};
  /*# engine.vhdl:97:18 */
  assign n3897 = r[37:6]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3898 = n3836;
      7'b0100000: n3898 = n3661;
      7'b0010000: n3898 = n3897;
      7'b0001000: n3898 = n3317;
      7'b0000100: n3898 = n3897;
      7'b0000010: n3898 = n3897;
      7'b0000001: n3898 = n2959;
      default: n3898 = n3897;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3899 = r[69:38]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3900 = n3838;
      7'b0100000: n3900 = n3663;
      7'b0010000: n3900 = n3899;
      7'b0001000: n3900 = n3319;
      7'b0000100: n3900 = n3899;
      7'b0000010: n3900 = n3899;
      7'b0000001: n3900 = n2961;
      default: n3900 = n3899;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3901 = r[101:70]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3902 = n3901;
      7'b0100000: n3902 = n3665;
      7'b0010000: n3902 = n3472;
      7'b0001000: n3902 = n3321;
      7'b0000100: n3902 = n3105;
      7'b0000010: n3902 = n3901;
      7'b0000001: n3902 = n3901;
      default: n3902 = n3901;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3903 = r[133:102]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3904 = n3903;
      7'b0100000: n3904 = n3667;
      7'b0010000: n3904 = n3474;
      7'b0001000: n3904 = n3159;
      7'b0000100: n3904 = n3903;
      7'b0000010: n3904 = n3903;
      7'b0000001: n3904 = n3903;
      default: n3904 = n3903;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3905 = r[139:134]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3906 = n3905;
      7'b0100000: n3906 = n3669;
      7'b0010000: n3906 = n3476;
      7'b0001000: n3906 = n3323;
      7'b0000100: n3906 = n3119;
      7'b0000010: n3906 = n3905;
      7'b0000001: n3906 = n3905;
      default: n3906 = n3905;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3907 = r[145:140]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3908 = n3907;
      7'b0100000: n3908 = n3671;
      7'b0010000: n3908 = n3478;
      7'b0001000: n3908 = n3174;
      7'b0000100: n3908 = n3907;
      7'b0000010: n3908 = n3907;
      7'b0000001: n3908 = n3907;
      default: n3908 = n3907;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3909 = r[177:146]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3910 = n3909;
      7'b0100000: n3910 = n3673;
      7'b0010000: n3910 = n3909;
      7'b0001000: n3910 = n3325;
      7'b0000100: n3910 = n3909;
      7'b0000010: n3910 = n3909;
      7'b0000001: n3910 = n3909;
      default: n3910 = n3909;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3911 = r[209:178]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3912 = n3840;
      7'b0100000: n3912 = n3675;
      7'b0010000: n3912 = n3911;
      7'b0001000: n3912 = n3911;
      7'b0000100: n3912 = n3911;
      7'b0000010: n3912 = n3911;
      7'b0000001: n3912 = n3911;
      default: n3912 = n3911;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3913 = r[241:210]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3914 = n3842;
      7'b0100000: n3914 = n3677;
      7'b0010000: n3914 = n3913;
      7'b0001000: n3914 = n3913;
      7'b0000100: n3914 = n3913;
      7'b0000010: n3914 = n3913;
      7'b0000001: n3914 = n3913;
      default: n3914 = n3913;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3915 = r[242]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3916 = n3844;
      7'b0100000: n3916 = n3578;
      7'b0010000: n3916 = n3480;
      7'b0001000: n3916 = n3915;
      7'b0000100: n3916 = n3915;
      7'b0000010: n3916 = n3915;
      7'b0000001: n3916 = n2963;
      default: n3916 = n3915;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3917 = r[247]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3918 = n3917;
      7'b0100000: n3918 = n3917;
      7'b0010000: n3918 = n3482;
      7'b0001000: n3918 = n3917;
      7'b0000100: n3918 = n3917;
      7'b0000010: n3918 = n3917;
      7'b0000001: n3918 = n3917;
      default: n3918 = n3917;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3919 = n2781;
      7'b0100000: n3919 = n2781;
      7'b0010000: n3919 = n2781;
      7'b0001000: n3919 = n2781;
      7'b0000100: n3919 = n2781;
      7'b0000010: n3919 = n2781;
      7'b0000001: n3919 = n2781;
      default: n3919 = n3895;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3920 = r[285:280]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3921 = n3846;
      7'b0100000: n3921 = n3920;
      7'b0010000: n3921 = n3920;
      7'b0001000: n3921 = n3920;
      7'b0000100: n3921 = n3920;
      7'b0000010: n3921 = n3920;
      7'b0000001: n3921 = n3920;
      default: n3921 = n3920;
    endcase
  /*# engine.vhdl:97:18 */
  assign n3922 = r[287:286]; // extract
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3923 = n3848;
      7'b0100000: n3923 = n3922;
      7'b0010000: n3923 = n3922;
      7'b0001000: n3923 = n3922;
      7'b0000100: n3923 = n3922;
      7'b0000010: n3923 = n3922;
      7'b0000001: n3923 = n3922;
      default: n3923 = n3922;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3924 = n3849;
      7'b0100000: n3924 = n3535;
      7'b0010000: n3924 = n2759;
      7'b0001000: n3924 = n2759;
      7'b0000100: n3924 = n3080;
      7'b0000010: n3924 = n2759;
      7'b0000001: n3924 = n2759;
      default: n3924 = n2759;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3925 = n2912;
      7'b0100000: n3925 = n3678;
      7'b0010000: n3925 = n2912;
      7'b0001000: n3925 = n3326;
      7'b0000100: n3925 = n2912;
      7'b0000010: n3925 = n2912;
      7'b0000001: n3925 = n2913;
      default: n3925 = n2912;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3927 = 1'b0;
      7'b0100000: n3927 = n3681;
      7'b0010000: n3927 = 1'b0;
      7'b0001000: n3927 = n3329;
      7'b0000100: n3927 = 1'b0;
      7'b0000010: n3927 = 1'b0;
      7'b0000001: n3927 = n2965;
      default: n3927 = 1'b0;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3930 = 1'b0;
      7'b0100000: n3930 = 1'b0;
      7'b0010000: n3930 = n3484;
      7'b0001000: n3930 = 1'b0;
      7'b0000100: n3930 = 1'b0;
      7'b0000010: n3930 = n3035;
      7'b0000001: n3930 = 1'b0;
      default: n3930 = 1'b0;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3938 = n3850;
      7'b0100000: n3938 = n3682;
      7'b0010000: n3938 = n2906;
      7'b0001000: n3938 = n3330;
      7'b0000100: n3938 = n2906;
      7'b0000010: n3938 = n2906;
      7'b0000001: n3938 = n2906;
      default: n3938 = n2906;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3939 = n3851;
      7'b0100000: n3939 = n3683;
      7'b0010000: n3939 = n2908;
      7'b0001000: n3939 = n3331;
      7'b0000100: n3939 = n2908;
      7'b0000010: n3939 = n2908;
      7'b0000001: n3939 = n2908;
      default: n3939 = n2908;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3941 = n3853;
      7'b0100000: n3941 = 32'b00000000000000000000000000000000;
      7'b0010000: n3941 = 32'b00000000000000000000000000000000;
      7'b0001000: n3941 = n3333;
      7'b0000100: n3941 = 32'b00000000000000000000000000000000;
      7'b0000010: n3941 = 32'b00000000000000000000000000000000;
      7'b0000001: n3941 = 32'b00000000000000000000000000000000;
      default: n3941 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3943 = n3855;
      7'b0100000: n3943 = 32'b00000000000000000000000000000000;
      7'b0010000: n3943 = 32'b00000000000000000000000000000000;
      7'b0001000: n3943 = n3335;
      7'b0000100: n3943 = 32'b00000000000000000000000000000000;
      7'b0000010: n3943 = 32'b00000000000000000000000000000000;
      7'b0000001: n3943 = 32'b00000000000000000000000000000000;
      default: n3943 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3945 = 8'b00000000;
      7'b0100000: n3945 = 8'b00000000;
      7'b0010000: n3945 = n3486;
      7'b0001000: n3945 = 8'b00000000;
      7'b0000100: n3945 = 8'b00000000;
      7'b0000010: n3945 = 8'b00000000;
      7'b0000001: n3945 = 8'b00000000;
      default: n3945 = 8'b00000000;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3947 = 8'b00000000;
      7'b0100000: n3947 = 8'b00000000;
      7'b0010000: n3947 = n3488;
      7'b0001000: n3947 = 8'b00000000;
      7'b0000100: n3947 = 8'b00000000;
      7'b0000010: n3947 = n3033;
      7'b0000001: n3947 = 8'b00000000;
      default: n3947 = 8'b00000000;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3949 = 1'b0;
      7'b0100000: n3949 = 1'b0;
      7'b0010000: n3949 = n3490;
      7'b0001000: n3949 = 1'b0;
      7'b0000100: n3949 = 1'b0;
      7'b0000010: n3949 = 1'b0;
      7'b0000001: n3949 = 1'b0;
      default: n3949 = 1'b0;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3951 = 1'b0;
      7'b0100000: n3951 = 1'b0;
      7'b0010000: n3951 = n3492;
      7'b0001000: n3951 = 1'b0;
      7'b0000100: n3951 = 1'b0;
      7'b0000010: n3951 = 1'b0;
      7'b0000001: n3951 = 1'b0;
      default: n3951 = 1'b0;
    endcase
  /*# engine.vhdl:217:17 */
  always @*
    case (n3896)
      7'b1000000: n3953 = 32'b00000000000000000000000000000000;
      7'b0100000: n3953 = 32'b00000000000000000000000000000000;
      7'b0010000: n3953 = n3494;
      7'b0001000: n3953 = 32'b00000000000000000000000000000000;
      7'b0000100: n3953 = 32'b00000000000000000000000000000000;
      7'b0000010: n3953 = 32'b00000000000000000000000000000000;
      7'b0000001: n3953 = 32'b00000000000000000000000000000000;
      default: n3953 = 32'b00000000000000000000000000000000;
    endcase
  /*# engine.vhdl:422:26 */
  assign n3959 = r[209:178]; // extract
  /*# engine.vhdl:422:31 */
  assign n3961 = n3959 != 32'b00000000000000000000000000000000;
  /*# engine.vhdl:423:39 */
  assign n3962 = r[241:210]; // extract
  /*# engine.vhdl:423:46 */
  assign n3964 = n3962 + 32'b00000000000000000000000000000001;
  /*# engine.vhdl:424:30 */
  assign n3965 = r[241:210]; // extract
  /*# engine.vhdl:424:37 */
  assign n3967 = n3965 + 32'b00000000000000000000000000000001;
  /*# engine.vhdl:424:46 */
  assign n3968 = r[209:178]; // extract
  /*# engine.vhdl:424:41 */
  assign n3969 = $unsigned(n3967) >= $unsigned(n3968);
  /*# engine.vhdl:428:59 */
  assign n3973 = r[5:0]; // extract
  /*# engine.vhdl:428:69 */
  assign n3974 = n2670[45:40]; // extract
  /*# engine.vhdl:428:62 */
  assign n3975 = n3973 != n3974;
  /*# engine.vhdl:428:45 */
  assign n3976 = r[5:0]; // extract
  /*# engine.vhdl:428:48 */
  assign n3978 = n3976 + 6'b000001;
  /*# engine.vhdl:428:52 */
  assign n3979 = n3975 ? n3978 : n3980;
  /*# engine.vhdl:428:87 */
  assign n3980 = n2670[51:46]; // extract
  /*# engine.vhdl:424:25 */
  assign n3981 = {1'b1, 32'b00000000000000000000000000000000};
  /*# engine.vhdl:97:18 */
  assign n3982 = r[5:0]; // extract
  /*# engine.vhdl:422:21 */
  assign n3983 = n3988 ? n3979 : n3982;
  /*# engine.vhdl:97:18 */
  assign n3984 = {n3916, n3964};
  /*# engine.vhdl:424:25 */
  assign n3985 = n3969 ? n3981 : n3984;
  /*# engine.vhdl:421:17 */
  assign n3986 = n4009 ? 1'b0 : n3918;
  /*# engine.vhdl:422:21 */
  assign n3988 = n3969 & n3961;
  /*# engine.vhdl:97:18 */
  assign n3989 = {n3916, n3914};
  /*# engine.vhdl:422:21 */
  assign n3990 = n3961 ? n3985 : n3989;
  /*# engine.vhdl:422:21 */
  assign n3991 = n3969 & n3961;
  /*# engine.vhdl:435:29 */
  assign n3993 = r[5:0]; // extract
  /*# engine.vhdl:435:38 */
  assign n3994 = n2670[45:40]; // extract
  /*# engine.vhdl:435:32 */
  assign n3995 = n3993 == n3994;
  /*# engine.vhdl:436:37 */
  assign n3996 = n2670[51:46]; // extract
  /*# engine.vhdl:438:35 */
  assign n3997 = r[5:0]; // extract
  /*# engine.vhdl:438:38 */
  assign n3999 = n3997 + 6'b000001;
  /*# engine.vhdl:435:21 */
  assign n4000 = n3995 ? n3996 : n3999;
  /*# engine.vhdl:433:21 */
  assign n4001 = n3927 ? n3925 : n4000;
  /*# engine.vhdl:421:17 */
  assign n4002 = n3930 ? n3983 : n4001;
  /*# engine.vhdl:422:21 */
  assign n4003 = n3990[31:0]; // extract
  /*# engine.vhdl:421:17 */
  assign n4004 = n3930 ? n4003 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:422:21 */
  assign n4005 = n3990[32]; // extract
  /*# engine.vhdl:421:17 */
  assign n4006 = n3930 ? n4005 : n3916;
  /*# engine.vhdl:97:18 */
  assign n4007 = r[246:243]; // extract
  /*# engine.vhdl:421:17 */
  assign n4008 = n3930 ? n4007 : n2811;
  /*# engine.vhdl:421:17 */
  assign n4009 = n3991 & n3930;
  /*# engine.vhdl:193:13 */
  assign n4010 = {n3923, n3921, n3919, n3986, n4008, n4006, n4004, n3912, n3910, n3908, n3906, n3904, n3902, n3900, n3898, n4002};
  /*# engine.vhdl:193:13 */
  assign n4011 = n4010[242:0]; // extract
  /*# engine.vhdl:97:18 */
  assign n4012 = r[242:0]; // extract
  /*# engine.vhdl:193:13 */
  assign n4013 = n2795 ? n4012 : n4011;
  /*# engine.vhdl:193:13 */
  assign n4014 = n4010[246:243]; // extract
  /*# engine.vhdl:193:13 */
  assign n4015 = n2795 ? n2798 : n4014;
  /*# engine.vhdl:193:13 */
  assign n4016 = n4010[287:247]; // extract
  /*# engine.vhdl:97:18 */
  assign n4017 = r[247]; // extract
  /*# engine.vhdl:97:18 */
  assign n4018 = {n2782, n2781, n4017};
  /*# engine.vhdl:193:13 */
  assign n4019 = n2795 ? n4018 : n4016;
  /*# engine.vhdl:193:13 */
  assign n4020 = n2795 ? n2759 : n3924;
  /*# engine.vhdl:193:13 */
  assign n4036 = n2795 ? 32'b00000000000000000000000000000000 : n3938;
  /*# engine.vhdl:193:13 */
  assign n4038 = n2795 ? 32'b00000000000000000000000000000000 : n3939;
  /*# engine.vhdl:193:13 */
  assign n4040 = n2795 ? 32'b00000000000000000000000000000000 : n3941;
  /*# engine.vhdl:193:13 */
  assign n4042 = n2795 ? 32'b00000000000000000000000000000000 : n3943;
  /*# engine.vhdl:193:13 */
  assign n4044 = n2795 ? 8'b00000000 : n3945;
  /*# engine.vhdl:193:13 */
  assign n4046 = n2795 ? 8'b00000000 : n3947;
  /*# engine.vhdl:193:13 */
  assign n4048 = n2795 ? 1'b0 : n3949;
  /*# engine.vhdl:193:13 */
  assign n4050 = n2795 ? 1'b0 : n3951;
  /*# engine.vhdl:193:13 */
  assign n4052 = n2795 ? 32'b00000000000000000000000000000000 : n3953;
  /*# engine.vhdl:192:9 */
  assign n4058 = {n4019, n4015, n4013};
  /*# engine.vhdl:97:18 */
  assign n4059 = {n2782, n2781, n2783};
  /*# engine.vhdl:192:9 */
  assign n4060 = enable ? n4058 : n4059;
  /*# engine.vhdl:192:9 */
  assign n4061 = enable ? n4020 : n2759;
  /*# engine.vhdl:192:9 */
  assign n4077 = enable ? n4036 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:192:9 */
  assign n4080 = enable ? n4038 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:192:9 */
  assign n4083 = enable ? n4040 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:192:9 */
  assign n4086 = enable ? n4042 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:192:9 */
  assign n4089 = enable ? n4044 : 8'b00000000;
  /*# engine.vhdl:192:9 */
  assign n4092 = enable ? n4046 : 8'b00000000;
  /*# engine.vhdl:192:9 */
  assign n4095 = enable ? n4048 : 1'b0;
  /*# engine.vhdl:192:9 */
  assign n4098 = enable ? n4050 : 1'b0;
  /*# engine.vhdl:192:9 */
  assign n4101 = enable ? n4052 : 32'b00000000000000000000000000000000;
  /*# engine.vhdl:449:32 */
  assign n4108 = r[416:385]; // extract
  /*# engine.vhdl:449:32 */
  assign n4109 = r[384:353]; // extract
  /*# engine.vhdl:449:32 */
  assign n4110 = r[352:321]; // extract
  /*# engine.vhdl:451:25 */
  assign n4111 = r[579:577]; // extract
  /*# engine.vhdl:451:30 */
  assign n4113 = n4111 - 3'b001;
  /*# engine.vhdl:447:9 */
  assign n4114 = {n4108, n4109, n4110};
  /*# engine.vhdl:97:18 */
  assign n4115 = r[448:353]; // extract
  /*# engine.vhdl:447:9 */
  assign n4116 = n4095 ? n4114 : n4115;
  /*# engine.vhdl:97:18 */
  assign n4117 = r[579:577]; // extract
  /*# engine.vhdl:447:9 */
  assign n4118 = n4095 ? n4113 : n4117;
  /*# engine.vhdl:97:18 */
  assign n4120 = r[352:321]; // extract
  /*# engine.vhdl:97:18 */
  assign n4121 = r[582:580]; // extract
  /*# engine.vhdl:97:18 */
  assign n4122 = r[576:449]; // extract
  /*# engine.vhdl:97:18 */
  assign n4123 = {n4121, n4118, n4122, n4116, n4120, n4061, n2760, n4060};
  /*# engine.vhdl:453:32 */
  assign n4124 = n4123[579:577]; // extract
  /*# engine.vhdl:453:37 */
  assign n4125 = {28'b0, n4124};  // uext
  /*# engine.vhdl:453:37 */
  assign n4127 = $unsigned(n4125) < $unsigned(31'b0000000000000000000000000000100);
  /*# engine.vhdl:453:26 */
  assign n4128 = n4127 & tx_push;
  /*# engine.vhdl:97:18 */
  assign n4129 = {n4121, n4118, n4122, n4116, n4120, n4061, n2760, n4060};
  /*# engine.vhdl:454:31 */
  assign n4130 = n4129[579:577]; // extract
  /*# engine.vhdl:454:18 */
  assign n4132 = n4130[1:0];  // trunc
  /*# engine.vhdl:454:18 */
  assign n4134 = 2'b11 - n4132;
  /*# engine.vhdl:97:18 */
  assign n4136 = {n4116, n4120};
  /*# engine.vhdl:97:18 */
  assign n4138 = {n4121, n4118, n4122, n4424, n4061, n2760, n4060};
  /*# engine.vhdl:455:25 */
  assign n4139 = n4138[579:577]; // extract
  /*# engine.vhdl:455:30 */
  assign n4141 = n4139 + 3'b001;
  /*# engine.vhdl:97:18 */
  assign n4142 = {n4116, n4120};
  /*# engine.vhdl:453:9 */
  assign n4143 = n4128 ? n4424 : n4142;
  /*# engine.vhdl:453:9 */
  assign n4144 = n4128 ? n4141 : n4118;
  /*# engine.vhdl:457:31 */
  assign n4145 = r[582:580]; // extract
  /*# engine.vhdl:457:36 */
  assign n4146 = {28'b0, n4145};  // uext
  /*# engine.vhdl:457:36 */
  assign n4148 = n4146 != 31'b0000000000000000000000000000000;
  /*# engine.vhdl:457:25 */
  assign n4149 = n4148 & rx_pop;
  /*# engine.vhdl:459:32 */
  assign n4150 = r[544:513]; // extract
  /*# engine.vhdl:459:32 */
  assign n4151 = r[512:481]; // extract
  /*# engine.vhdl:459:32 */
  assign n4152 = r[480:449]; // extract
  /*# engine.vhdl:461:25 */
  assign n4153 = r[582:580]; // extract
  /*# engine.vhdl:461:30 */
  assign n4155 = n4153 - 3'b001;
  /*# engine.vhdl:457:9 */
  assign n4156 = {n4150, n4151, n4152};
  /*# engine.vhdl:97:18 */
  assign n4157 = r[576:481]; // extract
  /*# engine.vhdl:457:9 */
  assign n4158 = n4149 ? n4156 : n4157;
  /*# engine.vhdl:457:9 */
  assign n4159 = n4149 ? n4155 : n4121;
  /*# engine.vhdl:97:18 */
  assign n4160 = r[480:449]; // extract
  /*# engine.vhdl:97:18 */
  assign n4161 = {n4159, n4144, n4158, n4160, n4143, n4061, n2760, n4060};
  /*# engine.vhdl:464:31 */
  assign n4162 = n4161[582:580]; // extract
  /*# engine.vhdl:464:18 */
  assign n4164 = n4162[1:0];  // trunc
  /*# engine.vhdl:464:18 */
  assign n4166 = 2'b11 - n4164;
  /*# engine.vhdl:97:18 */
  assign n4168 = {n4158, n4160};
  /*# engine.vhdl:97:18 */
  assign n4170 = {n4159, n4144, n4441, n4143, n4061, n2760, n4060};
  /*# engine.vhdl:465:25 */
  assign n4171 = n4170[582:580]; // extract
  /*# engine.vhdl:465:30 */
  assign n4173 = n4171 + 3'b001;
  /*# engine.vhdl:97:18 */
  assign n4174 = {n4158, n4160};
  /*# engine.vhdl:463:9 */
  assign n4175 = n4098 ? n4441 : n4174;
  /*# engine.vhdl:463:9 */
  assign n4176 = n4098 ? n4173 : n4159;
  /*# engine.vhdl:471:23 */
  assign n4179 = r[448:321]; // extract
  /*# engine.vhdl:97:18 */
  assign n4181 = n4177[320:6]; // extract
  /*# engine.vhdl:471:39 */
  assign n4182 = r[579:577]; // extract
  /*# engine.vhdl:472:23 */
  assign n4185 = r[576:449]; // extract
  /*# engine.vhdl:472:39 */
  assign n4186 = r[582:580]; // extract
  /*# engine.vhdl:468:9 */
  assign n4187 = {n4186, n4182, n4185, n4179, n4181, start_pc};
  /*# engine.vhdl:97:18 */
  assign n4188 = {n4176, n4144, n4175, n4143, n4061, n2760, n4060};
  /*# engine.vhdl:468:9 */
  assign n4189 = restart ? n4187 : n4188;
  /*# engine.vhdl:484:22 */
  assign n4200 = ~rst_n;
  /*# engine.vhdl:484:13 */
  assign n4202 = n4200 ? 583'b0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000 : rin;
  /*# engine.vhdl:483:9 */
  always @(posedge clk)
    n4205 <= n4202;
  /*# engine.vhdl:170:20 */
  assign n4206 = vis[n2738 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:170:31 */
  assign n4207 = prev[n2738 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:171:22 */
  assign n4208 = vis[n2738 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:171:60 */
  assign n4209 = vis[n2738 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:205:39 */
  assign n4210 = n2816[n2825 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:206:21 */
  assign n4211 = n2829[1]; // extract
  /*# engine.vhdl:206:21 */
  assign n4212 = ~n4211;
  /*# engine.vhdl:206:21 */
  assign n4213 = n2829[0]; // extract
  /*# engine.vhdl:206:21 */
  assign n4214 = ~n4213;
  /*# engine.vhdl:206:21 */
  assign n4215 = n4212 & n4214;
  /*# engine.vhdl:206:21 */
  assign n4216 = n4212 & n4213;
  /*# engine.vhdl:206:21 */
  assign n4217 = n4211 & n4214;
  /*# engine.vhdl:206:21 */
  assign n4218 = n4211 & n4213;
  /*# engine.vhdl:206:21 */
  assign n4219 = n2816[0]; // extract
  /*# engine.vhdl:206:21 */
  assign n4220 = n4215 ? 1'b0 : n4219;
  /*# engine.vhdl:206:21 */
  assign n4221 = n2816[1]; // extract
  /*# engine.vhdl:206:21 */
  assign n4222 = n4216 ? 1'b0 : n4221;
  /*# engine.vhdl:206:21 */
  assign n4223 = n2816[2]; // extract
  /*# engine.vhdl:206:21 */
  assign n4224 = n4217 ? 1'b0 : n4223;
  /*# engine.vhdl:206:21 */
  assign n4225 = n2816[3]; // extract
  /*# engine.vhdl:206:21 */
  assign n4226 = n4218 ? 1'b0 : n4225;
  /*# engine.vhdl:206:21 */
  assign n4227 = {n4226, n4224, n4222, n4220};
  /*# engine.vhdl:84:20 */
  assign n4228 = n2869 << n2871;
  /*# engine.vhdl:84:20 */
  assign n4230 = 5'b00000 - n2842;
  /*# engine.vhdl:84:20 */
  assign n4231 = n2869 >> n4230;
  /*# engine.vhdl:84:20 */
  assign n4232 = n4228 | n4231;
  /*# engine.vhdl:86:16 */
  assign n4233 = n2895 << n2896;
  /*# engine.vhdl:86:16 */
  assign n4235 = 5'b00000 - n2842;
  /*# engine.vhdl:86:16 */
  assign n4236 = n2895 >> n4235;
  /*# engine.vhdl:86:16 */
  assign n4237 = n4233 | n4236;
  /*# engine.vhdl:212:26 */
  assign n4238 = vis >> n2910;
  /*# engine.vhdl:212:26 */
  assign n4240 = 5'b00000 - n2909;
  /*# engine.vhdl:212:26 */
  assign n4241 = vis << n4240;
  /*# engine.vhdl:212:26 */
  assign n4242 = n4238 | n4241;
  /*# engine.vhdl:227:51 */
  assign n4243 = vis[n2949 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:234:49 */
  assign n4244 = vis[n2972 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:235:49 */
  assign n4245 = n4242[n2980 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:237:46 */
  assign n4246 = irq_in[n2968 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:239:37 */
  assign n4247 = n2968[2]; // extract
  /*# engine.vhdl:239:37 */
  assign n4248 = ~n4247;
  /*# engine.vhdl:239:37 */
  assign n4249 = n2968[1]; // extract
  /*# engine.vhdl:239:37 */
  assign n4250 = ~n4249;
  /*# engine.vhdl:239:37 */
  assign n4251 = n4248 & n4250;
  /*# engine.vhdl:239:37 */
  assign n4252 = n4248 & n4249;
  /*# engine.vhdl:239:37 */
  assign n4253 = n4247 & n4250;
  /*# engine.vhdl:239:37 */
  assign n4254 = n4247 & n4249;
  /*# engine.vhdl:239:37 */
  assign n4255 = n2968[0]; // extract
  /*# engine.vhdl:239:37 */
  assign n4256 = ~n4255;
  /*# engine.vhdl:239:37 */
  assign n4257 = n4251 & n4256;
  /*# engine.vhdl:239:37 */
  assign n4258 = n4251 & n4255;
  /*# engine.vhdl:239:37 */
  assign n4259 = n4252 & n4256;
  /*# engine.vhdl:239:37 */
  assign n4260 = n4252 & n4255;
  /*# engine.vhdl:239:37 */
  assign n4261 = n4253 & n4256;
  /*# engine.vhdl:239:37 */
  assign n4262 = n4253 & n4255;
  /*# engine.vhdl:239:37 */
  assign n4263 = n4254 & n4256;
  /*# engine.vhdl:239:37 */
  assign n4264 = n4254 & n4255;
  /*# engine.vhdl:239:37 */
  assign n4265 = n2995[0]; // extract
  /*# engine.vhdl:239:37 */
  assign n4266 = n4257 ? 1'b1 : n4265;
  /*# engine.vhdl:239:37 */
  assign n4267 = n2995[1]; // extract
  /*# engine.vhdl:239:37 */
  assign n4268 = n4258 ? 1'b1 : n4267;
  /*# engine.vhdl:239:37 */
  assign n4269 = n2995[2]; // extract
  /*# engine.vhdl:239:37 */
  assign n4270 = n4259 ? 1'b1 : n4269;
  /*# engine.vhdl:239:37 */
  assign n4271 = n2995[3]; // extract
  /*# engine.vhdl:239:37 */
  assign n4272 = n4260 ? 1'b1 : n4271;
  /*# engine.vhdl:239:37 */
  assign n4273 = n2995[4]; // extract
  /*# engine.vhdl:239:37 */
  assign n4274 = n4261 ? 1'b1 : n4273;
  /*# engine.vhdl:239:37 */
  assign n4275 = n2995[5]; // extract
  /*# engine.vhdl:239:37 */
  assign n4276 = n4262 ? 1'b1 : n4275;
  /*# engine.vhdl:239:37 */
  assign n4277 = n2995[6]; // extract
  /*# engine.vhdl:239:37 */
  assign n4278 = n4263 ? 1'b1 : n4277;
  /*# engine.vhdl:239:37 */
  assign n4279 = n2995[7]; // extract
  /*# engine.vhdl:239:37 */
  assign n4280 = n4264 ? 1'b1 : n4279;
  /*# engine.vhdl:239:37 */
  assign n4281 = {n4280, n4278, n4276, n4274, n4272, n4270, n4268, n4266};
  /*# engine.vhdl:84:20 */
  assign n4282 = n3203 << n3205;
  /*# engine.vhdl:84:20 */
  assign n4284 = 5'b00000 - n3178;
  /*# engine.vhdl:84:20 */
  assign n4285 = n3203 >> n4284;
  /*# engine.vhdl:84:20 */
  assign n4286 = n4282 | n4285;
  /*# engine.vhdl:86:16 */
  assign n4287 = n3229 << n3230;
  /*# engine.vhdl:86:16 */
  assign n4289 = 5'b00000 - n3178;
  /*# engine.vhdl:86:16 */
  assign n4290 = n3229 >> n4289;
  /*# engine.vhdl:86:16 */
  assign n4291 = n4287 | n4290;
  /*# engine.vhdl:84:20 */
  assign n4292 = n3269 << n3271;
  /*# engine.vhdl:84:20 */
  assign n4294 = 5'b00000 - n3244;
  /*# engine.vhdl:84:20 */
  assign n4295 = n3269 >> n4294;
  /*# engine.vhdl:84:20 */
  assign n4296 = n4292 | n4295;
  /*# engine.vhdl:86:16 */
  assign n4297 = n3295 << n3296;
  /*# engine.vhdl:86:16 */
  assign n4299 = 5'b00000 - n3244;
  /*# engine.vhdl:86:16 */
  assign n4300 = n3295 >> n4299;
  /*# engine.vhdl:86:16 */
  assign n4301 = n4297 | n4300;
  /*# engine.vhdl:348:37 */
  assign n4302 = n3430[2]; // extract
  /*# engine.vhdl:348:37 */
  assign n4303 = ~n4302;
  /*# engine.vhdl:348:37 */
  assign n4304 = n3430[1]; // extract
  /*# engine.vhdl:348:37 */
  assign n4305 = ~n4304;
  /*# engine.vhdl:348:37 */
  assign n4306 = n4303 & n4305;
  /*# engine.vhdl:348:37 */
  assign n4307 = n4303 & n4304;
  /*# engine.vhdl:348:37 */
  assign n4308 = n4302 & n4305;
  /*# engine.vhdl:348:37 */
  assign n4309 = n4302 & n4304;
  /*# engine.vhdl:348:37 */
  assign n4310 = n3430[0]; // extract
  /*# engine.vhdl:348:37 */
  assign n4311 = ~n4310;
  /*# engine.vhdl:348:37 */
  assign n4312 = n4306 & n4311;
  /*# engine.vhdl:348:37 */
  assign n4313 = n4306 & n4310;
  /*# engine.vhdl:348:37 */
  assign n4314 = n4307 & n4311;
  /*# engine.vhdl:348:37 */
  assign n4315 = n4307 & n4310;
  /*# engine.vhdl:348:37 */
  assign n4316 = n4308 & n4311;
  /*# engine.vhdl:348:37 */
  assign n4317 = n4308 & n4310;
  /*# engine.vhdl:348:37 */
  assign n4318 = n4309 & n4311;
  /*# engine.vhdl:348:37 */
  assign n4319 = n4309 & n4310;
  /*# engine.vhdl:348:37 */
  assign n4320 = n3434[0]; // extract
  /*# engine.vhdl:348:37 */
  assign n4321 = n4312 ? 1'b1 : n4320;
  /*# engine.vhdl:348:37 */
  assign n4322 = n3434[1]; // extract
  /*# engine.vhdl:348:37 */
  assign n4323 = n4313 ? 1'b1 : n4322;
  /*# engine.vhdl:348:37 */
  assign n4324 = n3434[2]; // extract
  /*# engine.vhdl:348:37 */
  assign n4325 = n4314 ? 1'b1 : n4324;
  /*# engine.vhdl:348:37 */
  assign n4326 = n3434[3]; // extract
  /*# engine.vhdl:348:37 */
  assign n4327 = n4315 ? 1'b1 : n4326;
  /*# engine.vhdl:348:37 */
  assign n4328 = n3434[4]; // extract
  /*# engine.vhdl:348:37 */
  assign n4329 = n4316 ? 1'b1 : n4328;
  /*# engine.vhdl:348:37 */
  assign n4330 = n3434[5]; // extract
  /*# engine.vhdl:348:37 */
  assign n4331 = n4317 ? 1'b1 : n4330;
  /*# engine.vhdl:348:37 */
  assign n4332 = n3434[6]; // extract
  /*# engine.vhdl:348:37 */
  assign n4333 = n4318 ? 1'b1 : n4332;
  /*# engine.vhdl:348:37 */
  assign n4334 = n3434[7]; // extract
  /*# engine.vhdl:348:37 */
  assign n4335 = n4319 ? 1'b1 : n4334;
  /*# engine.vhdl:348:37 */
  assign n4336 = {n4335, n4333, n4331, n4329, n4327, n4325, n4323, n4321};
  /*# engine.vhdl:350:37 */
  assign n4337 = n3430[2]; // extract
  /*# engine.vhdl:350:37 */
  assign n4338 = ~n4337;
  /*# engine.vhdl:350:37 */
  assign n4339 = n3430[1]; // extract
  /*# engine.vhdl:350:37 */
  assign n4340 = ~n4339;
  /*# engine.vhdl:350:37 */
  assign n4341 = n4338 & n4340;
  /*# engine.vhdl:350:37 */
  assign n4342 = n4338 & n4339;
  /*# engine.vhdl:350:37 */
  assign n4343 = n4337 & n4340;
  /*# engine.vhdl:350:37 */
  assign n4344 = n4337 & n4339;
  /*# engine.vhdl:350:37 */
  assign n4345 = n3430[0]; // extract
  /*# engine.vhdl:350:37 */
  assign n4346 = ~n4345;
  /*# engine.vhdl:350:37 */
  assign n4347 = n4341 & n4346;
  /*# engine.vhdl:350:37 */
  assign n4348 = n4341 & n4345;
  /*# engine.vhdl:350:37 */
  assign n4349 = n4342 & n4346;
  /*# engine.vhdl:350:37 */
  assign n4350 = n4342 & n4345;
  /*# engine.vhdl:350:37 */
  assign n4351 = n4343 & n4346;
  /*# engine.vhdl:350:37 */
  assign n4352 = n4343 & n4345;
  /*# engine.vhdl:350:37 */
  assign n4353 = n4344 & n4346;
  /*# engine.vhdl:350:37 */
  assign n4354 = n4344 & n4345;
  /*# engine.vhdl:350:37 */
  assign n4355 = n3440[0]; // extract
  /*# engine.vhdl:350:37 */
  assign n4356 = n4347 ? 1'b1 : n4355;
  /*# engine.vhdl:350:37 */
  assign n4357 = n3440[1]; // extract
  /*# engine.vhdl:350:37 */
  assign n4358 = n4348 ? 1'b1 : n4357;
  /*# engine.vhdl:350:37 */
  assign n4359 = n3440[2]; // extract
  /*# engine.vhdl:350:37 */
  assign n4360 = n4349 ? 1'b1 : n4359;
  /*# engine.vhdl:350:37 */
  assign n4361 = n3440[3]; // extract
  /*# engine.vhdl:350:37 */
  assign n4362 = n4350 ? 1'b1 : n4361;
  /*# engine.vhdl:350:37 */
  assign n4363 = n3440[4]; // extract
  /*# engine.vhdl:350:37 */
  assign n4364 = n4351 ? 1'b1 : n4363;
  /*# engine.vhdl:350:37 */
  assign n4365 = n3440[5]; // extract
  /*# engine.vhdl:350:37 */
  assign n4366 = n4352 ? 1'b1 : n4365;
  /*# engine.vhdl:350:37 */
  assign n4367 = n3440[6]; // extract
  /*# engine.vhdl:350:37 */
  assign n4368 = n4353 ? 1'b1 : n4367;
  /*# engine.vhdl:350:37 */
  assign n4369 = n3440[7]; // extract
  /*# engine.vhdl:350:37 */
  assign n4370 = n4354 ? 1'b1 : n4369;
  /*# engine.vhdl:350:37 */
  assign n4371 = {n4370, n4368, n4366, n4364, n4362, n4360, n4358, n4356};
  /*# engine.vhdl:356:53 */
  assign n4372 = irq_in[n3430 * 1 +: 1]; //(Bmux)
  /*# engine.vhdl:373:46 */
  assign n4373 = pins_now >> n3537;
  /*# engine.vhdl:373:46 */
  assign n4375 = 5'b00000 - n3536;
  /*# engine.vhdl:373:46 */
  assign n4376 = pins_now << n4375;
  /*# engine.vhdl:373:46 */
  assign n4377 = n4373 | n4376;
  /*# engine.vhdl:84:20 */
  assign n4378 = n3607 << n3609;
  /*# engine.vhdl:84:20 */
  assign n4380 = 5'b00000 - n3581;
  /*# engine.vhdl:84:20 */
  assign n4381 = n3607 >> n4380;
  /*# engine.vhdl:84:20 */
  assign n4382 = n4378 | n4381;
  /*# engine.vhdl:86:16 */
  assign n4383 = n3633 << n3634;
  /*# engine.vhdl:86:16 */
  assign n4385 = 5'b00000 - n3581;
  /*# engine.vhdl:86:16 */
  assign n4386 = n3633 >> n4385;
  /*# engine.vhdl:86:16 */
  assign n4387 = n4383 | n4386;
  /*# engine.vhdl:84:20 */
  assign n4388 = n3717 << n3719;
  /*# engine.vhdl:84:20 */
  assign n4390 = 5'b00000 - n3691;
  /*# engine.vhdl:84:20 */
  assign n4391 = n3717 >> n4390;
  /*# engine.vhdl:84:20 */
  assign n4392 = n4388 | n4391;
  /*# engine.vhdl:86:16 */
  assign n4393 = n3743 << n3744;
  /*# engine.vhdl:86:16 */
  assign n4395 = 5'b00000 - n3691;
  /*# engine.vhdl:86:16 */
  assign n4396 = n3743 >> n4395;
  /*# engine.vhdl:86:16 */
  assign n4397 = n4393 | n4396;
  /*# engine.vhdl:84:20 */
  assign n4398 = n3784 << n3786;
  /*# engine.vhdl:84:20 */
  assign n4400 = 5'b00000 - n3758;
  /*# engine.vhdl:84:20 */
  assign n4401 = n3784 >> n4400;
  /*# engine.vhdl:84:20 */
  assign n4402 = n4398 | n4401;
  /*# engine.vhdl:86:16 */
  assign n4403 = n3810 << n3811;
  /*# engine.vhdl:86:16 */
  assign n4405 = 5'b00000 - n3758;
  /*# engine.vhdl:86:16 */
  assign n4406 = n3810 >> n4405;
  /*# engine.vhdl:86:16 */
  assign n4407 = n4403 | n4406;
  /*# engine.vhdl:454:13 */
  assign n4408 = n4134[1]; // extract
  /*# engine.vhdl:454:13 */
  assign n4409 = ~n4408;
  /*# engine.vhdl:454:13 */
  assign n4410 = n4134[0]; // extract
  /*# engine.vhdl:454:13 */
  assign n4411 = ~n4410;
  /*# engine.vhdl:454:13 */
  assign n4412 = n4409 & n4411;
  /*# engine.vhdl:454:13 */
  assign n4413 = n4409 & n4410;
  /*# engine.vhdl:454:13 */
  assign n4414 = n4408 & n4411;
  /*# engine.vhdl:454:13 */
  assign n4415 = n4408 & n4410;
  /*# engine.vhdl:454:13 */
  assign n4416 = n4136[31:0]; // extract
  /*# engine.vhdl:454:13 */
  assign n4417 = n4412 ? tx_data : n4416;
  /*# engine.vhdl:454:13 */
  assign n4418 = n4136[63:32]; // extract
  /*# engine.vhdl:454:13 */
  assign n4419 = n4413 ? tx_data : n4418;
  /*# engine.vhdl:454:13 */
  assign n4420 = n4136[95:64]; // extract
  /*# engine.vhdl:454:13 */
  assign n4421 = n4414 ? tx_data : n4420;
  /*# engine.vhdl:454:13 */
  assign n4422 = n4136[127:96]; // extract
  /*# engine.vhdl:454:13 */
  assign n4423 = n4415 ? tx_data : n4422;
  /*# engine.vhdl:454:13 */
  assign n4424 = {n4423, n4421, n4419, n4417};
  /*# engine.vhdl:464:13 */
  assign n4425 = n4166[1]; // extract
  /*# engine.vhdl:464:13 */
  assign n4426 = ~n4425;
  /*# engine.vhdl:464:13 */
  assign n4427 = n4166[0]; // extract
  /*# engine.vhdl:464:13 */
  assign n4428 = ~n4427;
  /*# engine.vhdl:464:13 */
  assign n4429 = n4426 & n4428;
  /*# engine.vhdl:464:13 */
  assign n4430 = n4426 & n4427;
  /*# engine.vhdl:464:13 */
  assign n4431 = n4425 & n4428;
  /*# engine.vhdl:464:13 */
  assign n4432 = n4425 & n4427;
  /*# engine.vhdl:464:13 */
  assign n4433 = n4168[31:0]; // extract
  /*# engine.vhdl:464:13 */
  assign n4434 = n4429 ? n4101 : n4433;
  /*# engine.vhdl:464:13 */
  assign n4435 = n4168[63:32]; // extract
  /*# engine.vhdl:464:13 */
  assign n4436 = n4430 ? n4101 : n4435;
  /*# engine.vhdl:464:13 */
  assign n4437 = n4168[95:64]; // extract
  /*# engine.vhdl:464:13 */
  assign n4438 = n4431 ? n4101 : n4437;
  /*# engine.vhdl:464:13 */
  assign n4439 = n4168[127:96]; // extract
  /*# engine.vhdl:464:13 */
  assign n4440 = n4432 ? n4101 : n4439;
  /*# engine.vhdl:464:13 */
  assign n4441 = {n4440, n4438, n4436, n4434};
endmodule

module prog_mem_Brtl
  (input  clk,
   input  we,
   input  [7:0] waddr,
   input  [15:0] wdata,
   input  [3:0] pair,
   input  [23:0] raddr,
   output [63:0] rdata);
  wire [1:0] n2578;
  wire [4:0] n2583;
  wire [1:0] \rd[0]_b ;
  wire n2594;
  wire n2595;
  wire n2596;
  wire [1:0] n2597;
  wire [4:0] n2602;
  wire [1:0] \rd[1]_b ;
  wire n2610;
  wire n2611;
  wire n2612;
  wire [1:0] n2613;
  wire [4:0] n2618;
  wire [1:0] \rd[2]_b ;
  wire n2626;
  wire n2627;
  wire n2628;
  wire [1:0] n2629;
  wire [4:0] n2634;
  wire [1:0] \rd[3]_b ;
  wire n2642;
  wire n2643;
  wire n2644;
  wire [1:0] n2645;
  wire [4:0] n2650;
  wire [63:0] n2657;
  wire [6:0] n2660;
  wire [15:0] n2661; // mem_rd
  wire [6:0] n2662;
  wire [15:0] n2663; // mem_rd
  wire [6:0] n2664;
  wire [15:0] n2665; // mem_rd
  wire [6:0] n2666;
  wire [15:0] n2667; // mem_rd
  wire [6:0] n2668;
  assign rdata = n2657; //(module output)
  /*# prog_mem.vhdl:31:37 */
  assign n2578 = waddr[7:6]; // extract
  /*# prog_mem.vhdl:31:68 */
  assign n2583 = waddr[4:0]; // extract
  /*# prog_mem.vhdl:37:16 */
  assign \rd[0]_b  = n2597; // (signal)
  /*# prog_mem.vhdl:39:43 */
  assign n2594 = pair[0]; // extract
  /*# prog_mem.vhdl:39:65 */
  assign n2595 = raddr[23]; // extract
  /*# prog_mem.vhdl:39:53 */
  assign n2596 = n2595 & n2594;
  /*# prog_mem.vhdl:39:34 */
  assign n2597 = n2596 ? 2'b01 : 2'b00;
  /*# prog_mem.vhdl:40:47 */
  assign n2602 = raddr[22:18]; // extract
  /*# prog_mem.vhdl:37:16 */
  assign \rd[1]_b  = n2613; // (signal)
  /*# prog_mem.vhdl:39:43 */
  assign n2610 = pair[1]; // extract
  /*# prog_mem.vhdl:39:65 */
  assign n2611 = raddr[17]; // extract
  /*# prog_mem.vhdl:39:53 */
  assign n2612 = n2611 & n2610;
  /*# prog_mem.vhdl:39:34 */
  assign n2613 = n2612 ? 2'b10 : 2'b01;
  /*# prog_mem.vhdl:40:47 */
  assign n2618 = raddr[16:12]; // extract
  /*# prog_mem.vhdl:37:16 */
  assign \rd[2]_b  = n2629; // (signal)
  /*# prog_mem.vhdl:39:43 */
  assign n2626 = pair[2]; // extract
  /*# prog_mem.vhdl:39:65 */
  assign n2627 = raddr[11]; // extract
  /*# prog_mem.vhdl:39:53 */
  assign n2628 = n2627 & n2626;
  /*# prog_mem.vhdl:39:34 */
  assign n2629 = n2628 ? 2'b11 : 2'b10;
  /*# prog_mem.vhdl:40:47 */
  assign n2634 = raddr[10:6]; // extract
  /*# prog_mem.vhdl:37:16 */
  assign \rd[3]_b  = n2645; // (signal)
  /*# prog_mem.vhdl:39:43 */
  assign n2642 = pair[3]; // extract
  /*# prog_mem.vhdl:39:65 */
  assign n2643 = raddr[5]; // extract
  /*# prog_mem.vhdl:39:53 */
  assign n2644 = n2643 & n2642;
  /*# prog_mem.vhdl:39:34 */
  assign n2645 = n2644 ? 2'b00 : 2'b11;
  /*# prog_mem.vhdl:40:47 */
  assign n2650 = raddr[4:0]; // extract
  /*# prog_mem.vhdl:18:9 */
  assign n2657 = {n2667, n2665, n2663, n2661};
  /*# prog_mem.vhdl:40:25 */
  reg [15:0] mem[127:0] ; // memory
  assign n2661 = mem[n2660];
  assign n2663 = mem[n2662];
  assign n2665 = mem[n2664];
  assign n2667 = mem[n2666];
  always @(posedge clk)
    if (we)
      mem[n2668] <= wdata;
  /*# prog_mem.vhdl:40:27 */
  assign n2660 = {\rd[3]_b , n2650};
  /*# prog_mem.vhdl:40:25 */
  /*# prog_mem.vhdl:40:27 */
  assign n2662 = {\rd[2]_b , n2634};
  /*# prog_mem.vhdl:40:25 */
  /*# prog_mem.vhdl:40:27 */
  assign n2664 = {\rd[1]_b , n2618};
  /*# prog_mem.vhdl:40:25 */
  /*# prog_mem.vhdl:40:27 */
  assign n2666 = {\rd[0]_b , n2602};
  /*# prog_mem.vhdl:40:25 */
  /*# prog_mem.vhdl:31:51 */
  assign n2668 = {n2578, n2583};
  /*# prog_mem.vhdl:31:21 */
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

