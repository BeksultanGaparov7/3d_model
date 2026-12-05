// =====================================================================
//  OLED Gift Box  v3  (hollow case, parts held by double-sided tape)
//  ESP32-C3 SuperMini + M242OLED (2.42" SSD1309, 72.5 x 44 board)
//  + 1000 mAh LiPo (752248) + TP4056 USB-C charger/protection board
//  + 2x 6x6 buttons + slide switch + 1N5824 diode.  Lid + OLED held by
//  4x M2x10 machine screws that cut their own thread in 1.7 mm holes
//  in the posts (no nuts).  One port: the SuperMini's USB-C.
//
//  The inside is empty: no pockets or clips. Every part sits on a
//  ~1 mm double-sided foam tape pad. The case keeps only the cut-outs
//  (USB-C, switch lever, 2 button holes), the 4 screw posts and the lid.
//  The component positions below are the suggested layout; the fit
//  check proves everything has room there.
//
//  openscad -D 'part="base"' -o base.stl case.scad
// =====================================================================
part = "assembly";
$fn = 40;

// ---------- OLED (M242OLED) - measured --------------------------------
oled_l = 72.5; oled_w = 44.0; oled_t = 1.6;   // board; pins on a short edge
hole_in = 2.0; hole_d = 3.0;                   // hole centre 2 mm from both edges
glass_l = 62.0; glass_w = 39.5;                // black glass
glass_u0 = 6.0;                                // pin edge -> glass
glass_v0 = 2.0;                                // long edge -> glass
glass_t = 3.4;                                 // glass height above board (up to 5 is fine: it pokes through the window)
oled_back = 3.5;                               // tallest part on the back (coil, FPC connector)
hdr_drop = 4.0;                                // pin-header plastic + pins cut short, below the board

// ---------- ESP32-C3 SuperMini - measured -----------------------------
mcu_l = 25.0; mcu_w = 18; mcu_t = 1.0;          // 25 mm long without the USB-C, 18 wide, board < 1 mm
usb_w = 8.94; usb_h = 3.26; usb_l = 7.35; usb_over = 1.0;   // measured: USB-C sticks out 1 mm past the board edge
mcu_raise = 1.5;                               // rails under the board: room for the solder under its pins
usb_gap = 0.3;                                 // USB-C hole = socket outline + 0.3 mm each side (0.4 mm nozzle)

// ---------- battery - measured ----------------------------------------
bat_l = 50; bat_w = 22; bat_t = 7.5;            // 752248 = 7.5 mm thick max

// ---------- TP4056 USB-C charger + protection board - measured ---------
tp_l = 26.73; tp_w = 17.39; tp_pcb = 0.92;      // overall length incl. its USB-C, width, board thickness
tp_h = 4.13;  tp_usb_over = 1.0;                // board + USB-C (thickest point); USB-C sticks out 1 mm

// ---------- slide switch - measured -----------------------------------
sw_l = 8.55; sw_d = 3.73; sw_h = 3.58; sw_lever = 4.0;   // body; lever length assumed 4 mm (usual)
sw_pin = 3.5;                                   // pins, mounted pointing UP (switch upside down)

btn = 6.0; btn_body = 3.5; btn_total = 5.0;    // 6x6x5 tactile switch

// ---------- case ----------
tape = 1.0;                                    // double-sided foam tape under every part
clr = 0.3; wall = 2.0; floor_t = 1.6; lid_t = 1.6; r_out = 3.0;
fit = 0.15;                                    // SuperMini cradle fit
sfit = 0.25;                                   // lid skirt fit
skirt = 1.2;                                   // lid skirt wall = 3 lines of a 0.4 mm nozzle
so_h = 2.0;                                    // lid posts: board top -> lid underside
z_part = floor_t + tape;                       // underside of every taped part

in_w = oled_l + 2*clr;  in_h = oled_w + 2*clr;
W = in_w + 2*wall;      H = in_h + 2*wall;
z_oled  = z_part + bat_t + 0.3 + oled_back;    // OLED board bottom
z_ptop  = z_oled + oled_t;
z_wall  = z_ptop + so_h;
Ht      = z_wall + lid_t;

ox = wall + clr; oy = wall + clr;              // OLED board origin (pin edge at -X)
holes = [for (u=[hole_in, oled_l-hole_in], v=[hole_in, oled_w-hole_in]) [ox+u, oy+v]];
gx0 = ox + glass_u0; gy0 = oy + glass_v0;

// SuperMini: back-left, its USB-C in the -X wall (the socket face is flush with the outside)
mcu_x0 = usb_over;  usb_x0 = mcu_x0 - usb_over;   // socket face flush with the outside: the board's front end sits 1 mm deep in a wall pocket
mcu_y0 = 26.6;  mcu_cy = mcu_y0 + mcu_w/2;
mcu_z0 = floor_t + mcu_raise;
stop_x0 = mcu_x0 + mcu_l + 0.2; stop_t = 1.2;    // back stop with 2 snap hooks
usb_zc = mcu_z0 + mcu_t + usb_h/2;

// battery: front, along the -Y wall
bat_x0 = 8.3; bat_y0 = wall + clr;  bat_x1 = bat_x0 + bat_l; bat_y1 = bat_y0 + bat_w;

// TP4056: back-middle, its USB-C end towards the SuperMini (IN+ / IN- pads are there)
tp_x0 = stop_x0 + stop_t + 0.4;  tp_y0 = 27.0;
tp_px0 = tp_x0 + tp_usb_over;  tp_pl = tp_l - tp_usb_over;   // the board itself
tp_cy = tp_y0 + tp_w/2;

// buttons: back-right, pressed through the +Y wall
cap_fl = 0.9; cap_sq = 5.2;
btn_xs = [58.5, 66.0];
btn_y0 = H - wall - cap_fl - 0.3 - btn_total;  // 0.3 mm spare so the button is never pre-pressed
btn_zc = z_part + btn/2;

// diode 1N5824 (axial, body ~9.5 x 5.3 mm) in heat-shrink: front-right corner
dio = [11, 6, 6]; dio_x0 = 61; dio_y0 = 14;

// slide switch: right wall, upside down (pins up), lever through the wall
sw_yc = 35.0;  sw_x1 = W - wall;  sw_x0 = sw_x1 - sw_d;  sw_zc = z_part + sw_h/2;

// M2 screws: through lid + OLED holes into the posts
scr_len = 10; scr_d = 1.95;                    // M2x10 machine screw; tip ends at Ht-10
post_d = 7.0;  hang_d = 5.6;  pilot_d = 1.7;   // 1.7 mm = M2 thread-forming hole
hang_drop = 6.5;                                // its underside meets the wall this far lower: slope stays under 45 deg, prints without supports
hang_z = z_oled - 4.0;                         // the post above the SuperMini hangs from the corner walls (room for wires under it)

// ====================================================================
module rbox(s, r) { hull() for (x=[r, s[0]-r], y=[r, s[1]-r]) translate([x,y,0]) cylinder(r=r, h=s[2]); }
module rrect_x(w, h, r, len) { rotate([0,90,0]) hull() for (a=[-1,1], b=[-1,1]) translate([a*(h/2-r), b*(w/2-r), 0]) cylinder(r=r, h=len); }

// ------------------------------ BASE ---------------------------------
// SuperMini snap hooks over its back corners (they flex when the board clicks in)
module mcu_hooks() for (y = [mcu_y0, mcu_y0+mcu_w-2.4])
  translate([stop_x0, y, mcu_z0+mcu_t+0.1])
    hull() { translate([-0.7,0,0]) cube([1.6, 2.4, 0.3]); translate([0,0,0.8]) cube([0.9,2.4,0.01]); }

// hollow shell + 4 screw posts + a cradle for the SuperMini only; other parts go on tape
module base(hooks=true) {
  difference() {
    union() {
      difference() {
        rbox([W, H, z_wall], r_out);
        translate([wall, wall, floor_t]) rbox([in_w, in_h, z_wall], 1.0);
      }
      // 3 screw posts from the floor; the one above the SuperMini hangs from the corner walls
      for (i=[0,2,3]) translate([holes[i][0], holes[i][1], 0]) cylinder(d=post_d, h=z_oled);
      hull() {
        translate([holes[1][0], holes[1][1], hang_z]) cylinder(d=hang_d, h=z_oled-hang_z);
        translate([holes[1][0]-hang_d/2, H-wall-0.01, hang_z-hang_drop]) cube([hang_d, 0.01, z_oled-hang_z+hang_drop]);
      }
      // ---- SuperMini cradle: 2 rails under it, side guides, back stop (+ 2 snap hooks) ----
      for (y = [mcu_y0+5.0, mcu_y0+11.5]) translate([wall+8, y, floor_t-0.01]) cube([mcu_l-10, 1.5, mcu_raise+0.01]);
      for (y = [mcu_y0-fit-1.0, mcu_y0+mcu_w+fit])
        translate([wall-0.01, y, floor_t-0.01]) cube([mcu_l-2, 1.0, mcu_z0+mcu_t+0.8-floor_t]);
      difference() {
        translate([stop_x0, mcu_y0-1.2, floor_t-0.01]) cube([stop_t, mcu_w+2.4, mcu_z0+mcu_t+0.9-floor_t]);
        translate([stop_x0, mcu_cy, mcu_z0+mcu_t+0.9]) rotate([0,45,0]) cube([1.2, mcu_w+4, 1.2], center=true);
      }
      if (hooks) mcu_hooks();
    }
    // wall pocket for the board's front end (wall is 1 mm thick there) + USB-C hole the size of the socket
    translate([mcu_x0, mcu_y0-fit, floor_t]) cube([wall-mcu_x0+0.01, mcu_w+2*fit, mcu_z0+mcu_t+usb_h+0.5-floor_t]);
    translate([-0.01, mcu_cy, usb_zc]) rrect_x(usb_w+2*usb_gap, usb_h+2*usb_gap, (usb_h+2*usb_gap)/2-0.01, wall+0.02);
    // slide switch lever slot (tall: tape thickness may vary)
    translate([W-wall-0.01, sw_yc-2.6, sw_zc-1.5]) cube([wall+0.02, 5.2, 3.0]);
    // 1.7 mm holes: an M2 machine screw cuts its own thread in the plastic
    for (i=[0:3]) translate([holes[i][0], holes[i][1], Ht-scr_len-2.0]) cylinder(d=pilot_d, h=scr_len+3);
    // button plunger holes
    for (x = btn_xs) translate([x, H-wall-0.01, btn_zc]) rotate([-90,0,0]) cylinder(d=4.5, h=wall+0.02);
  }
}

// ------------------------------- LID ---------------------------------
module lid() {
  difference() {
    union() {
      translate([0,0,z_wall]) rbox([W, H, lid_t], r_out);
      for (p = holes) translate([p[0], p[1], z_ptop]) cylinder(d=4.4, h=so_h+0.01);
      // skirt inside the walls, above the OLED board
      translate([0,0,z_ptop+0.2]) difference() {
        translate([wall+sfit, wall+sfit, 0]) rbox([in_w-2*sfit, in_h-2*sfit, z_wall-z_ptop-0.19], 0.9);
        translate([wall+sfit+skirt, wall+sfit+skirt, -1]) rbox([in_w-2*sfit-2*skirt, in_h-2*sfit-2*skirt, 5], 0.5);
      }
    }
    // window = glass outline + 0.5 (the glass may poke through)
    translate([gx0-0.5, gy0-0.5, z_ptop]) cube([glass_l+1.0, glass_w+1.0, 10]);
    // countersunk M2 holes
    for (p = holes) translate([p[0], p[1], 0]) {
      translate([0,0,z_ptop-0.01]) cylinder(d=2.4, h=Ht);
      translate([0,0,Ht-1.1]) cylinder(d1=2.4, d2=4.4, h=1.11);
    }
  }
}
module screws() for (p=holes) translate([p[0], p[1], 0]) {
  translate([0,0,Ht-scr_len]) cylinder(d=scr_d, h=scr_len-1.0);
  translate([0,0,Ht-1.0]) cylinder(d1=scr_d, d2=3.9, h=1.0);
}

// --------------------------- BUTTON CAP ------------------------------
module cap_print() {
  translate([-cap_sq/2, -cap_sq/2, 0]) cube([cap_sq, cap_sq, cap_fl]);
  cylinder(d=4.0, h=cap_fl+wall+0.6);
  translate([0,0,cap_fl+wall+0.6]) cylinder(d1=4.0, d2=3.2, h=0.4);
}
module caps()  for (x=btn_xs) translate([x, H-wall-cap_fl, btn_zc]) rotate([-90,0,0]) cap_print();
module caps_print() for (i=[0,1]) translate([i*(cap_sq+4), 0, 0]) cap_print();

// ------------------------- COMPONENT MODELS --------------------------
module oled_pcb() difference() {
  translate([ox, oy, z_oled]) cube([oled_l, oled_w, oled_t]);
  for (p=holes) translate([p[0],p[1],z_oled-1]) cylinder(d=hole_d, h=4);
  translate([ox+oled_l-24, oy+oled_w-1.2, z_oled-1]) cube([14, 1.3, 4]);   // FPC slot
}
module oled_glass() translate([gx0, gy0, z_ptop]) cube([glass_l, glass_w, glass_t]);
module oled_back() {
  translate([ox+30, oy+12, z_oled-2.5]) cube([5, 20, 2.5]);         // FPC connector
  translate([ox+35, oy+16, z_oled-0.6]) cube([25, 12, 0.6]);        // ribbon
  translate([ox+48, oy+3, z_oled-oled_back]) cube([4.5, 4.5, oled_back]); // coil
  for (y=[oy+9, oy+13]) translate([ox+52, y, z_oled-2.0]) cube([3.5, 3, 2.0]); // tantalum caps
}
module oled_hdr() translate([ox+1.25, oy+oled_w/2-8.9, z_oled-hdr_drop]) cube([2.5, 17.8, hdr_drop]);

module mcu_pcb()   translate([mcu_x0, mcu_y0, mcu_z0]) cube([mcu_l, mcu_w, mcu_t]);
module mcu_pads()  for (i=[0:7], y=[mcu_y0+1.27, mcu_y0+mcu_w-1.27]) translate([mcu_x0+3.2+i*2.54, y, mcu_z0-0.02]) cylinder(d=1.7, h=mcu_t+0.04, $fn=16);
module mcu_usb()   translate([usb_x0, mcu_cy, mcu_z0+mcu_t]) hull() for (s=[-1,1])
                     translate([0, s*(usb_w/2-usb_h/2), usb_h/2]) rotate([0,90,0]) cylinder(d=usb_h, h=usb_l, $fn=24);
module mcu_chip()  translate([mcu_x0+11.5, mcu_cy-2.5, mcu_z0+mcu_t]) cube([5, 5, 0.9]);
module mcu_parts() { for (y=[mcu_cy-3.8, mcu_cy+0.8]) translate([mcu_x0+8.2, y, mcu_z0+mcu_t]) cube([3.0, 3.0, 1.4]);
                     translate([mcu_x0+19.5, mcu_cy+3.0, mcu_z0+mcu_t]) cube([2.6, 2.0, 0.8]);
                     translate([mcu_x0+19.8, mcu_cy-5.5, mcu_z0+mcu_t]) cube([1.5, 3.5, 0.8]); }

module battery()  translate([bat_x0, bat_y0, z_part]) rbox([bat_l, bat_w, bat_t], 1.2);

module tp_pcb()   difference() {
  translate([tp_px0, tp_y0, z_part]) cube([tp_pl, tp_w, tp_pcb]);
  for (p = [[tp_px0+1.4, tp_y0+1.6], [tp_px0+1.4, tp_y0+tp_w-1.6]]) translate([p[0], p[1], z_part-1]) cylinder(d=1.2, h=3, $fn=16);
}
module tp_pads()  {   // gold pads: IN+ / IN- by the USB-C, OUT+ B+ B- OUT- on the far edge
  for (p = [[tp_px0+1.4, tp_y0+1.6], [tp_px0+1.4, tp_y0+tp_w-1.6]]) translate([p[0], p[1], z_part-0.02]) difference() {
    cylinder(d=2.2, h=tp_pcb+0.04, $fn=20); translate([0,0,-1]) cylinder(d=1.2, h=3, $fn=16); }
  for (i=[0:3]) translate([tp_px0+tp_pl-2.4, tp_y0+2.4+i*4.2, z_part-0.02]) cube([1.6, 1.6, tp_pcb+0.04]);
}
module tp_usb()   translate([tp_x0, tp_cy, z_part+tp_pcb]) hull() for (s=[-1,1])
                     translate([0, s*(usb_w/2-(tp_h-tp_pcb)/2), (tp_h-tp_pcb)/2]) rotate([0,90,0]) cylinder(d=tp_h-tp_pcb, h=usb_l, $fn=24);
module tp_chips() {
  translate([tp_px0+10, tp_cy-2.5, z_part+tp_pcb]) cube([5, 4, 1.5]);       // TP4056 (SOP-8)
  translate([tp_px0+17.5, tp_y0+tp_w-6.5, z_part+tp_pcb]) cube([3, 3, 1.1]); // DW01
  translate([tp_px0+17.5, tp_y0+3, z_part+tp_pcb]) cube([3, 4.5, 1.1]);      // 8205A
  translate([tp_px0+7.5, tp_y0+tp_w-1.8, z_part+tp_pcb]) cube([6, 1.2, 0.5]); // LEDs
}

module buttons_body() for (x=btn_xs) translate([x-btn/2, btn_y0, btn_zc-btn/2]) cube([btn, btn_body, btn]);
module buttons_top()  for (x=btn_xs) translate([x-btn/2+0.3, btn_y0+btn_body-0.3, btn_zc-btn/2+0.3]) cube([btn-0.6, 0.31, btn-0.6]);
module buttons_stem() for (x=btn_xs) translate([x, btn_y0+btn_body, btn_zc]) rotate([-90,0,0]) cylinder(d=3.5, h=btn_total-btn_body);
module buttons_legs() for (x=btn_xs, sx=[-1,1], sz=[-1,1])                 // 4 legs per switch, out of its back
  translate([x+sx*3.25-0.35, btn_y0-3.5, btn_zc+sz*2.25-0.15]) cube([0.7, 3.5, 0.3]);
module diode()  translate([dio_x0, dio_y0, z_part]) cube(dio);
module sw_body()  translate([sw_x0, sw_yc-sw_l/2, z_part]) cube([sw_d, sw_l, sw_h]);
module sw_lever() translate([sw_x1-0.01, sw_yc-0.8-0.75, sw_zc-0.75]) cube([sw_lever, 1.5, 1.5]);
module sw_pins()  for (i=[-1:1]) translate([sw_x0+sw_d/2-0.3, sw_yc+i*2.54-0.1, z_part+sw_h]) cube([0.6, 0.2, sw_pin]);

// double-sided foam tape pads (slightly smaller than each part)
module tape() {
  translate([bat_x0+3, bat_y0+3, floor_t]) cube([bat_l-6, bat_w-6, tape]);
  translate([tp_px0+3, tp_y0+2, floor_t]) cube([tp_pl-6, tp_w-4, tape]);
  for (x=btn_xs) translate([x-2.5, btn_y0+0.3, floor_t]) cube([5, btn_body-0.6, tape]);
  translate([sw_x0+0.3, sw_yc-sw_l/2+0.5, floor_t]) cube([sw_d-0.6, sw_l-1, tape]);
  translate([dio_x0+2, dio_y0+0.5, floor_t]) cube([dio[0]-4, dio[1]-1, tape]);
}

// ----------------------------- SELECTOR ------------------------------
module show(n) {
  if (n=="base") base(); else if (n=="base_rigid") base(false); else if (n=="hooks") mcu_hooks();
  else if (n=="lid") lid(); else if (n=="screws") screws(); else if (n=="tape") tape();
  else if (n=="sw_body") sw_body(); else if (n=="sw_lever") sw_lever(); else if (n=="sw_pins") sw_pins();
  else if (n=="buttons_legs") buttons_legs();
  else if (n=="caps") caps(); else if (n=="cap") cap_print(); else if (n=="caps_print") caps_print();
  else if (n=="oled_pcb") oled_pcb(); else if (n=="oled_glass") oled_glass();
  else if (n=="oled_back") oled_back(); else if (n=="oled_hdr") oled_hdr();
  else if (n=="mcu_pcb") mcu_pcb(); else if (n=="mcu_pads") mcu_pads(); else if (n=="mcu_usb") mcu_usb();
  else if (n=="mcu_chip") mcu_chip(); else if (n=="mcu_parts") mcu_parts();
  else if (n=="battery") battery();
  else if (n=="tp_pcb") tp_pcb(); else if (n=="tp_pads") tp_pads(); else if (n=="tp_usb") tp_usb(); else if (n=="tp_chips") tp_chips();
  else if (n=="buttons_body") buttons_body(); else if (n=="buttons_top") buttons_top(); else if (n=="buttons_stem") buttons_stem();
  else if (n=="diode") diode();
}
if (part == "assembly") {
  color("Plum") base(); color("Plum", 0.4) lid(); color("White") caps(); color("Beige") tape();
  color("RoyalBlue") oled_pcb(); color("#111") oled_glass(); color("#333") oled_hdr();
  color("#222") mcu_pcb(); color("Silver") mcu_usb();
  color("Silver") battery(); color("MediumBlue") tp_pcb(); color("Silver") tp_usb(); color("#222") tp_chips();
  color("#222") buttons_body(); color("Orange") diode(); color("Gray") screws(); color("#222") sw_body(); color("Silver") sw_pins();
} else if (part == "dims") {
  echo(str("OUTER W=", W, " H=", H, " T=", Ht, " z_oled=", z_oled, " hang_z=", hang_z));
} else show(part);
