{ ... }:
let
  rk-f68-keymap = ''
    ;; RK F68 keymap — shared by all hosts (dongle / bluetooth / any port).
    ;; defsrc lists ONLY remapped keys; all others fall through.
    ;; Every layer row MUST follow this order:
    ;;   1-4:   4 5 9 0
    ;;   5-15:  q w e r t i o p [ ] \
    ;;   16-23: a s d f g h k l
    ;;   24-34: lsft z x c v b m , . / rsft
    ;;   35-36: lctl rctl          (lctl = compose, rctl = latex toggle)
    ;;   37-44: ins del pgup pgdn sysrq pause home end
    ;;          (main: pgup pgdn home end; fn: printscreen pause insert delete)

    (defsrc
    	4    5    9    0
    	q    w    e    r    t    i    o    p    [    ]    \
    	a    s    d    f    g    h    k    l
    	lsft z    x    c    v    b    m    ,    .    /    rsft
    	lctl rctl
    	ins  del  pgup pgdn sysrq pause home end
    	caps
    )


    (deflayer base
    	4    5    9    0
    	q    w    e    r    t    i    o    p    [    ]    \
    	a    s    d    f    g    h    k    l
    	lsft z    x    c    v    b    m    ,    .    /    rsft
    	lctl @ltx
    	pgup pgdn home end sysrq pause ins  del
    	del
    )


    (defalias
    	;; layers
    	ltx (layer-toggle latex)
    	lsf (layer-toggle latex-shifted)
    	lgr (layer-toggle latex-greek)
    	lgs (layer-toggle latex-greek-shifted)

    	;; brackets
    	ob #(\ o b { } lft)
    	ug #(\ u g { } lft)
    	vit #(\ v i t { } lft)
    	ang #(\ l e f t \ l a n g l e \ r i g h t \ r a n g l e lft lft lft lft lft lft lft lft lft lft lft lft lft spc spc lft)
    	mbr #(\ l e f t | \ r i g h t | lft lft lft lft lft lft lft spc spc lft)

    	;; math mode
    	mmd #(\ \( \ \) lft lft spc spc lft)
    	eqm #(\ [ \ ] lft lft spc spc lft)


    	;; common building blocks
    	frc #(\ f r a c { } { } lft lft lft)
    	sum #(\ s u m \ l i m i t s \_ { } ^ { } lft lft lft lft)
    	int #(\ i n t \ l i m i t s \_ { } ^ { } lft lft lft lft)
    	sqrt #(\ s q r t  { } lft)
    	lim #(\ l i m \ l i m i t s { } lft)

    	;; fonts and styles
    	mbb #(\ m a t h b b { } lft)
    	mbf #(\ m a t h b f { } lft)
    	mcal #(\ m a t h c a l { } lft)

    	;; environments
    	eq #(\ b e g i n { e q u a t i o n } ret ret \ e n d { e q u a t i o n } up)
    	al #(\ b e g i n { a l i g n } ret ret \ e n d { a l i g n } up)

    	;; greek letters
    	alf #(\ a l p h a)
    	bet #(\ b e t a)
    	gam #(\ g a m m a)
    	del #(\ d e l t a)
    	eps #(\ v a r e p s i l o n)
    	the #(\ t h e t a)
    	zet #(\ z e t a)
    	lam #(\ l a m b d a)
    	mu #(\ m u)
    	phi #(\ v a r p h i)
    	chi #(\ c h i)
    	omg #(\ o m e g a)

    	Gam #(\ G a m m a)
    	Del #(\ D e l t a)
    	The #(\ T h e t a)
    	Lam #(\ L a m b d a)
    	Phi #(\ P h i)
    	Omg #(\ O m e g a)

    	;; other
    	ref #(~ \ r e f { } lft)
    	cite #(~ \ c i t e { } lft)
    )

    (deflayer latex
    	@mmd @eqm  @ob  @ob
    	@sqrt w    @eq  @ref t    @int o    p    @ug  @ug  \
    	@al  @sum d    @frc @lgr h    @lim l
    	@lsf z    x    @cite @mbf b    @mbb ,    .    /    @lsf
    	lctl _
      pgup pgdn home end sysrq pause ins  del
      del
    )


    (deflayer latex-shifted
    	4    5    9    0
    	q    w    e    r    t    i    o    p    @vit @vit @mbr
    	a    s    d    f    @lgs h    k    l
    	_    z    x    c    v    b    m    @ang @ang /    _
    	lctl _
      pgup pgdn home end sysrq pause ins  del
      del
    )

    (deflayer latex-greek
    	4    5    9    0
    	q    @omg @eps r    @the i    @omg @phi [    ]    \
    	@alf s    @del @phi _    @chi k    @lam
    	@lgs @zet @chi @gam v    @bet @mu  ,    .    /    @lgs
    	lctl _
      pgup pgdn home end sysrq pause ins  del
      del
    )


    (deflayer latex-greek-shifted
    	4    5    9    0
    	q    @Omg e    r    @The i    @Omg @Phi [    ]    \
    	a    s    @Del @Phi _    h    k    @Lam
    	_    z    @Gam c    v    b    m    ,    .    /    _
    	lctl _
      pgup pgdn home end sysrq pause ins  del
      del
    )
  '';
in
{
  flake.nixosModules.kmonad =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.kmonad ];

      boot.kernelModules = [ "uinput" ];

      services.udev.extraRules = ''
        KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput", GROUP="input", MODE="0660"
        # RK F68 2.4GHz dongle — HID name ends with a TRAILING SPACE, match must include it
        KERNEL=="event*", SUBSYSTEM=="input", ATTRS{name}=="SINO WEALTH Gaming KB ", SYMLINK+="input/f68"
        # RK F68 bluetooth — reports as "RK-F68 5.0 Keyboard" (hyphen, no trailing space)
        KERNEL=="event*", SUBSYSTEM=="input", ATTRS{name}=="RK-F68 5.0 Keyboard", SYMLINK+="input/f68-bt"
      '';

      services.kmonad = {
        enable = true;

        keyboards.f68 = {
          device = "/dev/input/f68";
          defcfg = {
            enable = true;
            fallthrough = true;
            compose.key = "lctl";
          };
          config = rk-f68-keymap;
        };

        # same keymap over bluetooth — whichever connection is present gets grabbed
        keyboards.f68-bt = {
          device = "/dev/input/f68-bt";
          defcfg = {
            enable = true;
            fallthrough = true;
            compose.key = "lctl";
          };
          config = rk-f68-keymap;
        };
      };
    };
}
