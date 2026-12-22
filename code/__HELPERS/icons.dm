/*
IconProcs README

A BYOND library for manipulating icons and colors

by Lummox JR

version 1.0

The IconProcs library was made to make a lot of common icon operations much easier. BYOND's icon manipulation
routines are very capable but some of the advanced capabilities like using alpha transparency can be unintuitive to beginners.

CHANGING ICONS

Several new procs have been added to the /icon datum to simplify working with icons. To use them,
remember you first need to setup an /icon var like so:

GLOBAL_DATUM_INIT(my_icon, /icon, new('iconfile.dmi'))

icon/ChangeOpacity(amount = 1)
    A very common operation in DM is to try to make an icon more or less transparent. Making an icon more
    transparent is usually much easier than making it less so, however. This proc basically is a frontend
    for MapColors() which can change opacity any way you like, in much the same way that SetIntensity()
    can make an icon lighter or darker. If amount is 0.5, the opacity of the icon will be cut in half.
    If amount is 2, opacity is doubled and anything more than half-opaque will become fully opaque.
icon/GrayScale()
    Converts the icon to grayscale instead of a fully colored icon. Alpha values are left intact.
icon/ColorTone(tone)
    Similar to GrayScale(), this proc converts the icon to a range of black -> tone -> white, where tone is an
    RGB color (its alpha is ignored). This can be used to create a sepia tone or similar effect.
    See also the global ColorTone() proc.
icon/MinColors(icon)
    The icon is blended with a second icon where the minimum of each RGB pixel is the result.
    Transparency may increase, as if the icons were blended with ICON_ADD. You may supply a color in place of an icon.
icon/MaxColors(icon)
    The icon is blended with a second icon where the maximum of each RGB pixel is the result.
    Opacity may increase, as if the icons were blended with ICON_OR. You may supply a color in place of an icon.
icon/Opaque(background = "#000000")
    All alpha values are set to 255 throughout the icon. Transparent pixels become black, or whatever background color you specify.
icon/BecomeAlphaMask()
    You can convert a simple grayscale icon into an alpha mask to use with other icons very easily with this proc.
    The black parts become transparent, the white parts stay white, and anything in between becomes a translucent shade of white.
icon/AddAlphaMask(mask)
    The alpha values of the mask icon will be blended with the current icon. Anywhere the mask is opaque,
    the current icon is untouched. Anywhere the mask is transparent, the current icon becomes transparent.
    Where the mask is translucent, the current icon becomes more transparent.
icon/UseAlphaMask(mask, mode)
    Sometimes you may want to take the alpha values from one icon and use them on a different icon.
    This proc will do that. Just supply the icon whose alpha mask you want to use, and src will change
    so it has the same colors as before but uses the mask for opacity.

COLOR MANAGEMENT AND HSV

RGB isn't the only way to represent color. Sometimes it's more useful to work with a model called HSV, which stands for hue, saturation, and value.

    * The hue of a color describes where it is along the color wheel. It goes from red to yellow to green to
    cyan to blue to magenta and back to red.
    * The saturation of a color is how much color is in it. A color with low saturation will be more gray,
    and with no saturation at all it is a shade of gray.
    * The value of a color determines how bright it is. A high-value color is vivid, moderate value is dark,
    and no value at all is black.

Just as BYOND uses "#rrggbb" to represent RGB values, a similar format is used for HSV: "#hhhssvv". The hue is three
hex digits because it ranges from 0 to 0x5FF.

    * 0 to 0xFF - red to yellow
    * 0x100 to 0x1FF - yellow to green
    * 0x200 to 0x2FF - green to cyan
    * 0x300 to 0x3FF - cyan to blue
    * 0x400 to 0x4FF - blue to magenta
    * 0x500 to 0x5FF - magenta to red

Knowing this, you can figure out that red is "#000ffff" in HSV format, which is hue 0 (red), saturation 255 (as colorful as possible),
value 255 (as bright as possible). Green is "#200ffff" and blue is "#400ffff".

More than one HSV color can match the same RGB color.

Here are some procs you can use for color management:

ReadRGB(rgb)
    Takes an RGB string like "#ffaa55" and converts it to a list such as list(255,170,85). If an RGBA format is used
    that includes alpha, the list will have a fourth item for the alpha value.
hsv(hue, sat, val, apha)
    Counterpart to rgb(), this takes the values you input and converts them to a string in "#hhhssvv" or "#hhhssvvaa"
    format. Alpha is not included in the result if null.
ReadHSV(rgb)
    Takes an HSV string like "#100FF80" and converts it to a list such as list(256,255,128). If an HSVA format is used that
    includes alpha, the list will have a fourth item for the alpha value.
RGBtoHSV(rgb)
    Takes an RGB or RGBA string like "#ffaa55" and converts it into an HSV or HSVA color such as "#080aaff".
HSVtoRGB(hsv)
    Takes an HSV or HSVA string like "#080aaff" and converts it into an RGB or RGBA color such as "#ff55aa".
BlendRGB(rgb1, rgb2, amount)
    Blends between two RGB or RGBA colors using regular RGB blending. If amount is 0, the first color is the result;
    if 1, the second color is the result. 0.5 produces an average of the two. Values outside the 0 to 1 range are allowed as well.
    The returned value is an RGB or RGBA color.
BlendHSV(hsv1, hsv2, amount)
    Blends between two HSV or HSVA colors using HSV blending, which tends to produce nicer results than regular RGB
    blending because the brightness of the color is left intact. If amount is 0, the first color is the result; if 1,
    the second color is the result. 0.5 produces an average of the two. Values outside the 0 to 1 range are allowed as well.
    The returned value is an HSV or HSVA color.
BlendRGBasHSV(rgb1, rgb2, amount)
    Like BlendHSV(), but the colors used and the return value are RGB or RGBA colors. The blending is done in HSV form.
HueToAngle(hue)
    Converts a hue to an angle range of 0 to 360. Angle 0 is red, 120 is green, and 240 is blue.
AngleToHue(hue)
    Converts an angle to a hue in the valid range.
RotateHue(hsv, angle)
    Takes an HSV or HSVA value and rotates the hue forward through red, green, and blue by an angle from 0 to 360.
    (Rotating red by 60° produces yellow.) The result is another HSV or HSVA color with the same saturation and value
    as the original, but a different hue.
GrayScale(rgb)
    Takes an RGB or RGBA color and converts it to grayscale. Returns an RGB or RGBA string.
ColorTone(rgb, tone)
    Similar to GrayScale(), this proc converts an RGB or RGBA color to a range of black -> tone -> white instead of
    using strict shades of gray. The tone value is an RGB color; any alpha value is ignored.
*/

/*
Get Flat Icon DEMO by DarkCampainger

This is a test for the get flat icon proc, modified approprietly for icons and their states.
Probably not a good idea to run this unless you want to see how the proc works in detail.
mob
	icon = 'old_or_unused.dmi'
	icon_state = "green"

	Login()
		// Testing image underlays
		underlays += image(icon='old_or_unused.dmi',icon_state="red")
		underlays += image(icon='old_or_unused.dmi',icon_state="red", pixel_x = 32)
		underlays += image(icon='old_or_unused.dmi',icon_state="red", pixel_x = -32)

		// Testing image overlays
		add_overlay(image(icon='old_or_unused.dmi',icon_state="green", pixel_x = 32, pixel_y = -32))
		add_overlay(image(icon='old_or_unused.dmi',icon_state="green", pixel_x = 32, pixel_y = 32))
		add_overlay(image(icon='old_or_unused.dmi',icon_state="green", pixel_x = -32, pixel_y = -32))

		// Testing icon file overlays (defaults to mob's state)
		add_overlay('_flat_demoIcons2.dmi')

		// Testing icon_state overlays (defaults to mob's icon)
		add_overlay("white")

		// Testing dynamic icon overlays
		var/icon/I = icon('old_or_unused.dmi', icon_state="aqua")
		I.Shift(NORTH,16,1)
		add_overlay(I)

		// Testing dynamic image overlays
		I=image(icon=I,pixel_x = -32, pixel_y = 32)
		add_overlay(I)

		// Testing object types (and layers)
		add_overlay(/obj/effect/overlayTest)

		loc = locate (10,10,1)
	verb
		Browse_Icon()
			set name = "1. Browse Icon"
			// Give it a name for the cache
			var/iconName = "[ckey(src.name)]_flattened.dmi"
			// Send the icon to src's local cache
			src<<browse_rsc(getFlatIcon(src), iconName)
			// Display the icon in their browser
			var/datum/browser/popup = new(src, "icon_browser", "Icon")
		popup.set_content("<body bgcolor='#000000'><p><img src='[iconName]'></p></body>")
		popup.open()

		Output_Icon()
			set name = "2. Output Icon"
			to_chat(src, "Icon is: [icon2base64html(getFlatIcon(src))]")

		Label_Icon()
			set name = "3. Label Icon"
			// Give it a name for the cache
			var/iconName = "[ckey(src.name)]_flattened.dmi"
			// Copy the file to the rsc manually
			var/icon/I = fcopy_rsc(getFlatIcon(src))
			// Send the icon to src's local cache
			src<<browse_rsc(I, iconName)
			// Update the label to show it
			winset(src,"imageLabel","image='[REF(I)]'");

		Add_Overlay()
			set name = "4. Add Overlay"
			add_overlay(image(icon='old_or_unused.dmi',icon_state="yellow",pixel_x = rand(-64,32), pixel_y = rand(-64,32))

		Stress_Test()
			set name = "5. Stress Test"
			for(var/i = 0 to 1000)
				// The third parameter forces it to generate a new one, even if it's already cached
				getFlatIcon(src,0,2)
				if(prob(5))
					Add_Overlay()
			Browse_Icon()

		Cache_Test()
			set name = "6. Cache Test"
			for(var/i = 0 to 1000)
				getFlatIcon(src)
			Browse_Icon()

/obj/effect/overlayTest
	icon = 'old_or_unused.dmi'
	icon_state = "blue"
	pixel_x = -24
	pixel_y = 24
	layer = TURF_LAYER // Should appear below the rest of the overlays

world
	view = "7x7"
	maxx = 20
	maxy = 20
	maxz = 1
*/

#define TO_HEX_DIGIT(n) ascii2text((n&15) + ((n&15)<10 ? 48 : 87))


	// Multiply all alpha values by this float
/icon/proc/ChangeOpacity(opacity = 1)
	MapColors(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,opacity, 0,0,0,0)

// Convert to grayscale
/icon/proc/GrayScale()
	MapColors(0.3,0.3,0.3, 0.59,0.59,0.59, 0.11,0.11,0.11, 0,0,0)

/icon/proc/ColorTone(tone)
	GrayScale()

	var/list/TONE = ReadRGB(tone)
	var/gray = round(TONE[1]*0.3 + TONE[2]*0.59 + TONE[3]*0.11, 1)

	var/icon/upper = (255-gray) ? new(src) : null

	if(gray)
		MapColors(255/gray,0,0, 0,255/gray,0, 0,0,255/gray, 0,0,0)
		Blend(tone, ICON_MULTIPLY)
	else SetIntensity(0)
	if(255-gray)
		upper.Blend(rgb(gray,gray,gray), ICON_SUBTRACT)
		upper.MapColors((255-TONE[1])/(255-gray),0,0,0, 0,(255-TONE[2])/(255-gray),0,0, 0,0,(255-TONE[3])/(255-gray),0, 0,0,0,0, 0,0,0,1)
		Blend(upper, ICON_ADD)

// Take the minimum color of two icons; combine transparency as if blending with ICON_ADD
/icon/proc/MinColors(icon)
	var/icon/I = new(src)
	I.Opaque()
	I.Blend(icon, ICON_SUBTRACT)
	Blend(I, ICON_SUBTRACT)

// Take the maximum color of two icons; combine opacity as if blending with ICON_OR
/icon/proc/MaxColors(icon)
	var/icon/I
	if(isicon(icon))
		I = new(icon)
	else
		// solid color
		I = new(src)
		I.Blend("#000000", ICON_OVERLAY)
		I.SwapColor("#000000", null)
		I.Blend(icon, ICON_OVERLAY)
	var/icon/J = new(src)
	J.Opaque()
	I.Blend(J, ICON_SUBTRACT)
	Blend(I, ICON_OR)

// make this icon fully opaque--transparent pixels become black
/icon/proc/Opaque(background = "#000000")
	SwapColor(null, background)
	MapColors(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,0, 0,0,0,1)

// Change a grayscale icon into a white icon where the original color becomes the alpha
// I.e., black -> transparent, gray -> translucent white, white -> solid white
/icon/proc/BecomeAlphaMask()
	SwapColor(null, "#000000ff")	// don't let transparent become gray
	MapColors(0,0,0,0.3, 0,0,0,0.59, 0,0,0,0.11, 0,0,0,0, 1,1,1,0)

/icon/proc/UseAlphaMask(mask)
	Opaque()
	AddAlphaMask(mask)

/icon/proc/AddAlphaMask(mask)
	var/icon/M = new(mask)
	M.Blend("#ffffff", ICON_SUBTRACT)
	// apply mask
	Blend(M, ICON_ADD)

/*
	HSV format is represented as "#hhhssvv" or "#hhhssvvaa"

	Hue ranges from 0 to 0x5ff (1535)

		0x000 = red
		0x100 = yellow
		0x200 = green
		0x300 = cyan
		0x400 = blue
		0x500 = magenta

	Saturation is from 0 to 0xff (255)

		More saturation = more color
		Less saturation = more gray

	Value ranges from 0 to 0xff (255)

		Higher value means brighter color
 */

GLOBAL_LIST_EMPTY(readrgb_cache)

/proc/ReadRGB(rgb)
	if(!rgb)
		return
	var/list/cached = GLOB.readrgb_cache[rgb]
	if(cached)
		return cached.Copy()

	// interpret the HSV or HSVA value
	var/i=1,start=1
	if(text2ascii(rgb) == 35) ++start // skip opening #
	var/ch,which=0,r=0,g=0,b=0,alpha=0,usealpha
	var/digits=0
	for(i=start, i<=length(rgb), ++i)
		ch = text2ascii(rgb, i)
		if(ch < 48 || (ch > 57 && ch < 65) || (ch > 70 && ch < 97) || ch > 102)
			break
		++digits
		if(digits == 8)
			break

	var/single = digits < 6
	if(digits != 3 && digits != 4 && digits != 6 && digits != 8)
		return
	if(digits == 4 || digits == 8)
		usealpha = 1
	for(i=start, digits>0, ++i)
		ch = text2ascii(rgb, i)
		if(ch >= 48 && ch <= 57)
			ch -= 48
		else if(ch >= 65 && ch <= 70)
			ch -= 55
		else if(ch >= 97 && ch <= 102)
			ch -= 87
		else
			break
		--digits
		switch(which)
			if(0)
				r = (r << 4) | ch
				if(single)
					r |= r << 4
					++which
				else if(!(digits & 1))
					++which
			if(1)
				g = (g << 4) | ch
				if(single)
					g |= g << 4
					++which
				else if(!(digits & 1))
					++which
			if(2)
				b = (b << 4) | ch
				if(single)
					b |= b << 4
					++which
				else if(!(digits & 1))
					++which
			if(3)
				alpha = (alpha << 4) | ch
				if(single)
					alpha |= alpha << 4

	var/list/result = list(r, g, b)
	if(usealpha)
		result += alpha
	var/list/cache = GLOB.readrgb_cache
	cache[rgb] = result
	if(length(cache) > 512)
		cache.Cut(1, 129) // Evict oldest 25%
	return result.Copy()

/proc/ReadHSV(hsv)
	if(!hsv)
		return

	// interpret the HSV or HSVA value
	var/i=1,start=1
	if(text2ascii(hsv) == 35)
		++start // skip opening #
	var/ch,which=0,hue=0,sat=0,val=0,alpha=0,usealpha
	var/digits=0
	for(i=start, i<=length(hsv), ++i)
		ch = text2ascii(hsv, i)
		if(ch < 48 || (ch > 57 && ch < 65) || (ch > 70 && ch < 97) || ch > 102)
			break
		++digits
		if(digits == 9)
			break
	if(digits > 7)
		usealpha = 1
	if(digits <= 4)
		++which
	if(digits <= 2)
		++which
	for(i=start, digits>0, ++i)
		ch = text2ascii(hsv, i)
		if(ch >= 48 && ch <= 57)
			ch -= 48
		else if(ch >= 65 && ch <= 70)
			ch -= 55
		else if(ch >= 97 && ch <= 102)
			ch -= 87
		else
			break
		--digits
		switch(which)
			if(0)
				hue = (hue << 4) | ch
				if(digits == (usealpha ? 6 : 4))
					++which
			if(1)
				sat = (sat << 4) | ch
				if(digits == (usealpha ? 4 : 2))
					++which
			if(2)
				val = (val << 4) | ch
				if(digits == (usealpha ? 2 : 0))
					++which
			if(3)
				alpha = (alpha << 4) | ch

	. = list(hue, sat, val)
	if(usealpha)
		. += alpha

/proc/HSVtoRGB(hsv)
	if(!hsv)
		return "#000000"
	var/list/HSV = ReadHSV(hsv)
	if(!HSV)
		return "#000000"

	var/hue = HSV[1]
	var/sat = HSV[2]
	var/val = HSV[3]

	// Compress hue into easier-to-manage range
	hue -= hue >> 8
	if(hue >= 0x5fa)
		hue -= 0x5fa

	var/hi,mid,lo,r,g,b
	hi = val
	lo = round((255 - sat) * val / 255, 1)
	mid = lo + round(abs(round(hue, 510) - hue) * (hi - lo) / 255, 1)
	if(hue >= 765)
		if(hue >= 1275) {r=hi;  g=lo;  b=mid}
		else if(hue >= 1020) {r=mid; g=lo;  b=hi }
		else {r=lo;  g=mid; b=hi }
	else
		if(hue >= 510) {r=lo;  g=hi;  b=mid}
		else if(hue >= 255) {r=mid; g=hi;  b=lo }
		else {r=hi;  g=mid; b=lo }

	return (HSV.len > 3) ? rgb(r,g,b,HSV[4]) : rgb(r,g,b)

/proc/RGBtoHSV(rgb)
	if(!rgb)
		return "#0000000"
	var/list/RGB = ReadRGB(rgb)
	if(!RGB)
		return "#0000000"

	var/r = RGB[1]
	var/g = RGB[2]
	var/b = RGB[3]
	var/hi = max(r,g,b)
	var/lo = min(r,g,b)

	var/val = hi
	var/sat = hi ? round((hi-lo) * 255 / hi, 1) : 0
	var/hue = 0

	if(sat)
		var/dir
		var/mid
		if(hi == r)
			if(lo == b) {hue=0; dir=1; mid=g}
			else {hue=1535; dir=-1; mid=b}
		else if(hi == g)
			if(lo == r) {hue=512; dir=1; mid=b}
			else {hue=511; dir=-1; mid=r}
		else if(hi == b)
			if(lo == g) {hue=1024; dir=1; mid=r}
			else {hue=1023; dir=-1; mid=g}
		hue += dir * round((mid-lo) * 255 / (hi-lo), 1)

	return hsv(hue, sat, val, (RGB.len>3 ? RGB[4] : null))

/proc/hsv(hue, sat, val, alpha)
	if(hue < 0 || hue >= 1536)
		hue %= 1536
	if(hue < 0)
		hue += 1536
	if((hue & 0xFF) == 0xFF)
		++hue
		if(hue >= 1536)
			hue = 0
	if(sat < 0)
		sat = 0
	if(sat > 255)
		sat = 255
	if(val < 0)
		val = 0
	if(val > 255)
		val = 255
	. = "#"
	. += TO_HEX_DIGIT(hue >> 8)
	. += TO_HEX_DIGIT(hue >> 4)
	. += TO_HEX_DIGIT(hue)
	. += TO_HEX_DIGIT(sat >> 4)
	. += TO_HEX_DIGIT(sat)
	. += TO_HEX_DIGIT(val >> 4)
	. += TO_HEX_DIGIT(val)
	if(!isnull(alpha))
		if(alpha < 0)
			alpha = 0
		if(alpha > 255)
			alpha = 255
		. += TO_HEX_DIGIT(alpha >> 4)
		. += TO_HEX_DIGIT(alpha)

/*
	Smooth blend between HSV colors

	amount=0 is the first color
	amount=1 is the second color
	amount=0.5 is directly between the two colors

	amount<0 or amount>1 are allowed
 */
/proc/BlendHSV(hsv1, hsv2, amount)
	var/list/HSV1 = ReadHSV(hsv1)
	var/list/HSV2 = ReadHSV(hsv2)

	// add missing alpha if needed
	if(HSV1.len < HSV2.len)
		HSV1 += 255
	else if(HSV2.len < HSV1.len)
		HSV2 += 255
	var/usealpha = HSV1.len > 3

	// normalize hsv values in case anything is screwy
	if(HSV1[1] > 1536)
		HSV1[1] %= 1536
	if(HSV2[1] > 1536)
		HSV2[1] %= 1536
	if(HSV1[1] < 0)
		HSV1[1] += 1536
	if(HSV2[1] < 0)
		HSV2[1] += 1536
	if(!HSV1[3]) {HSV1[1] = 0; HSV1[2] = 0}
	if(!HSV2[3]) {HSV2[1] = 0; HSV2[2] = 0}

	// no value for one color means don't change saturation
	if(!HSV1[3])
		HSV1[2] = HSV2[2]
	if(!HSV2[3])
		HSV2[2] = HSV1[2]
	// no saturation for one color means don't change hues
	if(!HSV1[2])
		HSV1[1] = HSV2[1]
	if(!HSV2[2])
		HSV2[1] = HSV1[1]

	// Compress hues into easier-to-manage range
	HSV1[1] -= HSV1[1] >> 8
	HSV2[1] -= HSV2[1] >> 8

	var/hue_diff = HSV2[1] - HSV1[1]
	if(hue_diff > 765)
		hue_diff -= 1530
	else if(hue_diff <= -765)
		hue_diff += 1530

	var/hue = round(HSV1[1] + hue_diff * amount, 1)
	var/sat = round(HSV1[2] + (HSV2[2] - HSV1[2]) * amount, 1)
	var/val = round(HSV1[3] + (HSV2[3] - HSV1[3]) * amount, 1)
	var/alpha = usealpha ? round(HSV1[4] + (HSV2[4] - HSV1[4]) * amount, 1) : null

	// normalize hue
	if(hue < 0 || hue >= 1530)
		hue %= 1530
	if(hue < 0)
		hue += 1530
	// decompress hue
	hue += round(hue / 255)

	return hsv(hue, sat, val, alpha)

/*
	Smooth blend between RGB colors

	amount=0 is the first color
	amount=1 is the second color
	amount=0.5 is directly between the two colors

	amount<0 or amount>1 are allowed
 */
/proc/BlendRGB(rgb1, rgb2, amount)
	var/list/RGB1 = ReadRGB(rgb1)
	var/list/RGB2 = ReadRGB(rgb2)
	if(!RGB1 || !RGB2)
		return RGB1 ? rgb(RGB1[1], RGB1[2], RGB1[3]) : (RGB2 ? rgb(RGB2[1], RGB2[2], RGB2[3]) : "#000000")

	// add missing alpha if needed
	if(RGB1.len < RGB2.len)
		RGB1 += 255
	else if(RGB2.len < RGB1.len)
		RGB2 += 255
	var/usealpha = RGB1.len > 3

	var/r = round(RGB1[1] + (RGB2[1] - RGB1[1]) * amount, 1)
	var/g = round(RGB1[2] + (RGB2[2] - RGB1[2]) * amount, 1)
	var/b = round(RGB1[3] + (RGB2[3] - RGB1[3]) * amount, 1)
	var/alpha = usealpha ? round(RGB1[4] + (RGB2[4] - RGB1[4]) * amount, 1) : null

	return isnull(alpha) ? rgb(r, g, b) : rgb(r, g, b, alpha)

/proc/BlendRGBasHSV(rgb1, rgb2, amount)
	return HSVtoRGB(RGBtoHSV(rgb1), RGBtoHSV(rgb2), amount)

/proc/HueToAngle(hue)
	// normalize hsv in case anything is screwy
	if(hue < 0 || hue >= 1536)
		hue %= 1536
	if(hue < 0)
		hue += 1536
	// Compress hue into easier-to-manage range
	hue -= hue >> 8
	return hue / (1530/360)

/proc/AngleToHue(angle)
	// normalize hsv in case anything is screwy
	if(angle < 0 || angle >= 360)
		angle -= 360 * round(angle / 360)
	var/hue = angle * (1530/360)
	// Decompress hue
	hue += round(hue / 255)
	return hue


// positive angle rotates forward through red->green->blue
/proc/RotateHue(hsv, angle)
	var/list/HSV = ReadHSV(hsv)

	// normalize hsv in case anything is screwy
	if(HSV[1] >= 1536)
		HSV[1] %= 1536
	if(HSV[1] < 0)
		HSV[1] += 1536

	// Compress hue into easier-to-manage range
	HSV[1] -= HSV[1] >> 8

	if(angle < 0 || angle >= 360)
		angle -= 360 * round(angle / 360)
	HSV[1] = round(HSV[1] + angle * (1530/360), 1)

	// normalize hue
	if(HSV[1] < 0 || HSV[1] >= 1530)
		HSV[1] %= 1530
	if(HSV[1] < 0)
		HSV[1] += 1530
	// decompress hue
	HSV[1] += round(HSV[1] / 255)

	return hsv(HSV[1], HSV[2], HSV[3], (HSV.len > 3 ? HSV[4] : null))

// Convert an rgb color to grayscale
/proc/GrayScale(rgb)
	var/list/RGB = ReadRGB(rgb)
	var/gray = RGB[1]*0.3 + RGB[2]*0.59 + RGB[3]*0.11
	return (RGB.len > 3) ? rgb(gray, gray, gray, RGB[4]) : rgb(gray, gray, gray)

// Change grayscale color to black->tone->white range
/proc/ColorTone(rgb, tone)
	var/list/RGB = ReadRGB(rgb)
	var/list/TONE = ReadRGB(tone)

	var/gray = RGB[1]*0.3 + RGB[2]*0.59 + RGB[3]*0.11
	var/tone_gray = TONE[1]*0.3 + TONE[2]*0.59 + TONE[3]*0.11

	if(gray <= tone_gray)
		return BlendRGB("#000000", tone, gray/(tone_gray || 1))
	else
		return BlendRGB(tone, "#ffffff", (gray-tone_gray)/((255-tone_gray) || 1))


//Used in the OLD chem colour mixing algorithm
/proc/GetColors(hex)
	hex = uppertext(hex)
	// No alpha set? Default to full alpha.
	if(length(hex) == 7)
		hex += "FF"
	var/hi1 = text2ascii(hex, 2) // R
	var/lo1 = text2ascii(hex, 3) // R
	var/hi2 = text2ascii(hex, 4) // G
	var/lo2 = text2ascii(hex, 5) // G
	var/hi3 = text2ascii(hex, 6) // B
	var/lo3 = text2ascii(hex, 7) // B
	var/hi4 = text2ascii(hex, 8) // A
	var/lo4 = text2ascii(hex, 9) // A
	return list(((hi1>= 65 ? hi1-55 : hi1-48)<<4) | (lo1 >= 65 ? lo1-55 : lo1-48),
		((hi2 >= 65 ? hi2-55 : hi2-48)<<4) | (lo2 >= 65 ? lo2-55 : lo2-48),
		((hi3 >= 65 ? hi3-55 : hi3-48)<<4) | (lo3 >= 65 ? lo3-55 : lo3-48),
		((hi4 >= 65 ? hi4-55 : hi4-48)<<4) | (lo4 >= 65 ? lo4-55 : lo4-48))

/// Memoised cache of `icon_states(icon_file, mode)` results, keyed by "[icon file]|[mode]".
/// DMI files do not change at runtime, so this never needs invalidation. In practice it is
/// bounded by the number of distinct compile-time DMIs, but it is soft-capped anyway.
/// В переписи памяти этот список виден ГЛУБОКИМИ слотами: ~31 стейт на файл, так что
/// 77 тыс. слотов в конце раунда - это ~2,4 тыс. ключей при капе 4096 (потолок ~130 тыс.
/// слотов, около мегабайта). Рост за раунд - прогрев кэша, не утечка.
/// IMPORTANT: callers MUST NOT mutate the returned list — treat it as read-only.
GLOBAL_LIST_EMPTY(cached_icon_states_by_file)
/// Soft cap on cached_icon_states_by_file entries (each value is a list of state names).
#define ICON_STATES_FILE_CACHE_MAX 4096

/// `icon_states()` but memoised for icon *files*. Runtime `/icon` datums have
/// unstable refs (GC reuse) so those fall through to an uncached lookup.
/proc/cached_icon_states(icon_file, mode = 0)
	var/file_name = "[icon_file]"
	// A runtime icon assigned to an appearance becomes an unnamed resource, so every one shares the key.
	if(!length(file_name) || istype(icon_file, /icon))
		return icon_states(icon_file, mode)
	var/key = "[file_name]|[mode]"
	. = GLOB.cached_icon_states_by_file[key]
	if(isnull(.))
		. = icon_states(icon_file, mode)
		GLOB.cached_icon_states_by_file[key] = .
		if(length(GLOB.cached_icon_states_by_file) > ICON_STATES_FILE_CACHE_MAX)
			GLOB.cached_icon_states_by_file.Cut(1, (ICON_STATES_FILE_CACHE_MAX / 4) + 1) // evict oldest 25%

/// "[файл]" => list(стейт => TRUE): поиск стейта по ключу вместо прохода по списку icon_states().
GLOBAL_LIST_EMPTY(icon_state_sets_by_file)

/// Есть ли в DMI-файле стейт с таким именем. Отсутствующий стейт BYOND молча рисует безымянным стейтом файла.
/proc/icon_exists(icon_file, state)
	if(isnull(icon_file) || isnull(state))
		return FALSE
	var/file_name = "[icon_file]"
	if(!length(file_name) || istype(icon_file, /icon))
		return (state in icon_states(icon_file))
	var/list/states = GLOB.icon_state_sets_by_file[file_name]
	if(!states)
		states = list()
		for(var/existing in icon_states(icon_file))
			states[existing] = TRUE
		GLOB.icon_state_sets_by_file[file_name] = states
	return states[state] || FALSE

/// Memoised cache: does `(icon file, icon_state)` have N/E/W frames? Used by getFlatIcon
/// to decide whether an atom is single-directional. Pure function of immutable DMI data,
/// but soft-capped so a long-running round can't accumulate one entry per (DMI, state) seen.
GLOBAL_LIST_EMPTY(cached_icon_state_directional)
/// Soft cap on cached_icon_state_directional entries (each value is a single boolean).
#define ICON_STATE_DIRECTIONAL_CACHE_MAX 8192

/// Число направлений у стейтов DMI-файла, "[файл]" => list(стейт => dirs). FALSE - файл rust-g не прочитал.
GLOBAL_LIST_EMPTY(cached_dmi_state_dirs)
#define DMI_STATE_DIRS_CACHE_MAX 1024

/// Направления всех стейтов файла одним чтением заголовка DMI. Три пробных icon() на стейт стоили до 1.7 мс.
/proc/dmi_state_dirs(file_name)
	. = GLOB.cached_dmi_state_dirs[file_name]
	if(!isnull(.))
		return . || null
	var/list/state_dirs = FALSE
	if(findtext(file_name, ".dmi", -4))
		// Ошибку чтения rust-g отдаёт текстом, не JSON: такой файл молча уходит на пробные icon().
		var/raw_metadata = RUSTG_CALL(RUST_G, "dmi_read_metadata")(file_name)
		var/list/metadata = copytext(raw_metadata, 1, 2) == "{" ? safe_json_decode(raw_metadata, null) : null
		if(islist(metadata) && islist(metadata["states"]))
			state_dirs = list()
			for(var/list/state_data as anything in metadata["states"])
				// Стейт движения BYOND берёт только для шага, icon() отдаёт обычный с тем же именем.
				if(!islist(state_data) || state_data["movement"])
					continue
				var/state_name = "[state_data["name"]]"
				if(!state_dirs[state_name])
					state_dirs[state_name] = state_data["dirs"]
	GLOB.cached_dmi_state_dirs[file_name] = state_dirs
	if(length(GLOB.cached_dmi_state_dirs) > DMI_STATE_DIRS_CACHE_MAX)
		GLOB.cached_dmi_state_dirs.Cut(1, (DMI_STATE_DIRS_CACHE_MAX / 4) + 1)
	return state_dirs || null

/// Returns TRUE if the given icon_state in the given icon has any of NORTH/EAST/WEST frames.
/proc/icon_state_has_directional_frames(icon_file, icon_state)
	var/static/list/checkdirs = list(NORTH, EAST, WEST)
	if(!icon_file)
		return FALSE
	var/file_name = "[icon_file]"
	if(!length(file_name) || istype(icon_file, /icon))
		for(var/checkdir in checkdirs)
			if(length(icon_states(icon(icon_file, icon_state, checkdir))))
				return TRUE
		return FALSE
	var/key = "[file_name]|[icon_state]"
	. = GLOB.cached_icon_state_directional[key]
	if(!isnull(.))
		return .
	var/list/state_dirs = dmi_state_dirs(file_name)
	var/dirs = state_dirs?["[icon_state]"]
	if(dirs)
		. = dirs > 1
	else
		. = FALSE
		for(var/checkdir in checkdirs)
			if(length(icon_states(icon(icon_file, icon_state, checkdir))))
				. = TRUE
				break
	GLOB.cached_icon_state_directional[key] = .
	if(length(GLOB.cached_icon_state_directional) > ICON_STATE_DIRECTIONAL_CACHE_MAX)
		GLOB.cached_icon_state_directional.Cut(1, (ICON_STATE_DIRECTIONAL_CACHE_MAX / 4) + 1) // evict oldest 25%

// Собирает /atom или /image в одну иконку. icon_offsets получает смещение её исходной точки привязки.
// Камера передаёт photo_transform вместе с icon_offsets. Эта обработка матриц может уступать тик.
/proc/getFlatIcon(image/A, defdir, deficon, defstate, defblend, start = TRUE, no_anim = FALSE, list/icon_offsets = null, photo_transform = null, list/photo_immersion = null)
	//Define... defines.
	var/static/icon/flat_template = icon('icons/effects/effects.dmi', "nothing")

	#define FLAT_ICON_FIRST_FRAME 1
	#define BLANK icon(flat_template)
	#define SET_SELF(SETVAR) do { \
		var/icon/SELF_ICON=icon(icon(curicon, curstate, base_icon_dir),"",SOUTH,no_anim?FLAT_ICON_FIRST_FRAME:null); \
		if(A.alpha<255) { \
			SELF_ICON.Blend(rgb(255,255,255,A.alpha),ICON_MULTIPLY);\
		} \
		if(A.color) { \
			if(islist(A.color)){ \
				SELF_ICON.MapColors(arglist(A.color))} \
			else{ \
				SELF_ICON.Blend(A.color,ICON_MULTIPLY)} \
		} \
		##SETVAR=SELF_ICON;\
		} while (0)

	#define INDEX_X_LOW 1
	#define INDEX_X_HIGH 2
	#define INDEX_Y_LOW 3
	#define INDEX_Y_HIGH 4

	#define flatX1 flat_size[INDEX_X_LOW]
	#define flatX2 flat_size[INDEX_X_HIGH]
	#define flatY1 flat_size[INDEX_Y_LOW]
	#define flatY2 flat_size[INDEX_Y_HIGH]
	#define addX1 add_size[INDEX_X_LOW]
	#define addX2 add_size[INDEX_X_HIGH]
	#define addY1 add_size[INDEX_Y_LOW]
	#define addY2 add_size[INDEX_Y_HIGH]

	if(!isnull(icon_offsets))
		icon_offsets["x"] = 0
		icon_offsets["y"] = 0
	if(!A || A.alpha <= 0)
		return BLANK
	if(photo_transform)
		if(is_camera_hidden_appearance(A))
			return null
		if(isnull(icon_offsets))
			icon_offsets = list("x" = 0, "y" = 0)

	var/noIcon = FALSE
	if(start)
		if(!defdir)
			defdir = A.dir
		if(!deficon)
			deficon = A.icon
		if(!defstate)
			defstate = A.icon_state
		if(!defblend)
			defblend = A.blend_mode

	var/curicon = A.icon || deficon
	var/curstate = A.icon_state || defstate

	if(!((noIcon = (!curicon))))
		var/list/curstates = cached_icon_states(curicon)
		if(!(curstate in curstates))
			if("" in curstates)
				curstate = ""
			else
				noIcon = TRUE // Do not render this object.

	var/curdir
	var/base_icon_dir	//We'll use this to get the icon state to display if not null BUT NOT pass it to overlays as the dir we have

	//These should use the parent's direction (most likely)
	if(!A.dir || A.dir == SOUTH)
		curdir = defdir
	else
		curdir = A.dir

	//Determines if there's directionals. Result is memoised per (icon file, icon_state)
	//since it is a pure function of immutable DMI data — this used to be a documented CPU hog.
	if(!noIcon && curdir != SOUTH && !icon_state_has_directional_frames(curicon, curstate))
		base_icon_dir = SOUTH
	//

	if(!base_icon_dir)
		base_icon_dir = curdir

	ASSERT(!BLEND_DEFAULT)		//I might just be stupid but lets make sure this define is 0.

	var/curblend = A.blend_mode || defblend
	var/pivot_x = world.icon_size / 2
	var/pivot_y = world.icon_size / 2
	var/matrix/pose = photo_transform ? A.transform : null
	var/matrix/layer_pose
	if(pose && pose.a == 1 && !pose.b && !pose.c && !pose.d && pose.e == 1 && !pose.f)
		pose = null

	if(A.overlays.len || A.underlays.len)
		var/icon/flat = BLANK
		// Layers will be a sorted list of icons/overlays, based on the order in which they are displayed
		var/list/layers = list()
		var/image/copy
		var/list/untransformed_layers
		// Add the atom's icon itself, without pixel_x/y offsets.
		if(!noIcon)
			copy = image(icon=curicon, icon_state=curstate, layer=A.layer, dir=base_icon_dir)
			copy.color = A.color
			copy.alpha = A.alpha
			copy.blend_mode = curblend
			layers[copy] = A.layer

		// Loop through the underlays, then overlays, sorting them into the layers list
		for(var/process_set in 0 to 1)
			var/list/process = process_set? A.overlays : A.underlays
			for(var/i in 1 to process.len)
				var/image/current = process[i]
				if(!current)
					continue
				if(current.plane != FLOAT_PLANE && current.plane != A.plane)
					// На фото сохраняем цвет надсветовых деталей, но не их служебные эмиссивные копии.
					if(!photo_transform || PLANE_TO_TRUE(current.plane) != ABOVE_LIGHTING_PLANE)
						continue
				var/current_layer = current.layer
				if(current_layer < 0)
					if(current_layer <= -1000)
						if(photo_transform)
							continue
						// Второй выход мимо хвостового учёта: оверлей ниже -1000 отдаёт
						// собранную заготовку прямо отсюда. Считаем здесь по тем же
						// правилам, что и в хвосте (только внешний вызов), иначе книга
						// молча недосчитывает целые иконки - а молчаливый недосчёт
						// неотличим от честного нуля, ради чего книга и заводилась.
						if(start)
							note_flat_icon_built(flat)
						return flat
					current_layer = process_set + A.layer + current_layer / 1000

				if(pose && (current.appearance_flags & RESET_TRANSFORM) && (!(A.appearance_flags & KEEP_TOGETHER) || (current.appearance_flags & KEEP_APART)))
					LAZYADD(untransformed_layers, current)

				for(var/p in 1 to layers.len)
					var/image/cmp = layers[p]
					if(current_layer < layers[cmp])
						layers.Insert(p, current)
						break
				layers[current] = current_layer

		//sortTim(layers, GLOBAL_PROC_REF(cmp_image_layer_asc))

		var/icon/add // Icon of overlay being added

		// Current dimensions of flattened icon
		var/list/flat_size = list(1, flat.Width(), 1, flat.Height())
		// Dimensions of overlay being added
		var/list/add_size[4]

		var/list/rc_overlays = null // flat list
		var/list/layer_offsets
		var/icon/base_icon
		if(untransformed_layers)
			// Слои должны сохранить порядок даже при разных матрицах, поэтому сводим их после преобразования.
			layer_offsets = list()
			if(copy)
				base_icon = icon(copy.icon, copy.icon_state, base_icon_dir, no_anim ? FLAT_ICON_FIRST_FRAME : null)
				pivot_x = base_icon.Width() / 2 - A.icon_w
				pivot_y = base_icon.Height() / 2 - A.icon_z

		for(var/V in layers)
			var/image/I = V
			if(I.alpha == 0)
				continue

			// Вложенный слой может расширить свою плоскую иконку влево или вниз (например,
			// попиксельная раскраска маркинга). Тогда у ребёнка появляются поля, и без поправки
			// он ляжет в родителя со сдвигом на величину этих полей.
			var/list/child_offsets = (photo_transform || length(I.overlays) || length(I.underlays)) ? list() : null
			var/pixel_left = I.pixel_x
			var/pixel_bottom = I.pixel_y

			if(I == copy) // 'I' is an /image based on the object being flattened.
				curblend = BLEND_OVERLAY
				add = base_icon || icon(I.icon, I.icon_state, base_icon_dir, no_anim ? FLAT_ICON_FIRST_FRAME : null)
				if(photo_transform)
					pixel_left -= A.icon_w
					pixel_bottom -= A.icon_z
					pivot_x = add.Width() / 2 + pixel_left
					pivot_y = add.Height() / 2 + pixel_bottom
			else // 'I' is an appearance object.
				add = getFlatIcon(image(I), curdir, curicon, curstate, curblend, FALSE, no_anim, child_offsets, photo_transform)
				if(photo_transform)
					pixel_left += I.pixel_w - child_offsets["x"]
					pixel_bottom += I.pixel_z - child_offsets["y"]
					// Режим родителя применяется к готовой иконке при наложении на сцену.
					curblend = I.blend_mode || BLEND_OVERLAY
				else if(child_offsets)
					pixel_left -= child_offsets["x"]
					pixel_bottom -= child_offsets["y"]
			if(add && layer_offsets && !(I in untransformed_layers))
				layer_offsets["x"] = -pixel_left
				layer_offsets["y"] = -pixel_bottom
				add = call(photo_transform)(add, pose, layer_offsets, pivot_x, pivot_y, A.appearance_flags & PIXEL_SCALE)
				pixel_left = -layer_offsets["x"]
				pixel_bottom = -layer_offsets["y"]
			if(!add)
				continue
			// Find the new dimensions of the flat icon to fit the added overlay
			add_size = list(
				min(flatX1, pixel_left + 1),
				max(flatX2, pixel_left + add.Width()),
				min(flatY1, pixel_bottom + 1),
				max(flatY2, pixel_bottom + add.Height())
			)

			if(flat_size ~! add_size)
				// Resize the flattened icon so the new icon fits
				flat.Crop(
				addX1 - flatX1 + 1,
				addY1 - flatY1 + 1,
				addX2 - flatX1 + 1,
				addY2 - flatY1 + 1
				)
				flat_size = add_size.Copy()
				if(!isnull(icon_offsets))
					icon_offsets["x"] = 1 - flatX1
					icon_offsets["y"] = 1 - flatY1

			// Blend the overlay into the flattened icon
			if(I != copy && (I.appearance_flags & RESET_COLOR))
				if(!rc_overlays)
					rc_overlays = list()
				rc_overlays += add
				rc_overlays += blendMode2iconMode(curblend)
				rc_overlays += pixel_left
				rc_overlays += pixel_bottom
			else if(photo_transform)
				flat.blend_camera_layer(add, blendMode2iconMode(curblend), pixel_left + 2 - flatX1, pixel_bottom + 2 - flatY1)
			else
				flat.Blend(add, blendMode2iconMode(curblend), pixel_left + 2 - flatX1, pixel_bottom + 2 - flatY1)

		if(A.color)
			if(islist(A.color))
				flat.MapColors(arglist(A.color))
			else
				flat.Blend(A.color, ICON_MULTIPLY)

		if(A.alpha < 255)
			flat.Blend(rgb(255, 255, 255, A.alpha), ICON_MULTIPLY)

		// Применение RESET_COLOR overlays ПОСЛЕ parent color/alpha
		if(rc_overlays)
			for(var/rc_i = 1, rc_i <= rc_overlays.len, rc_i += 4)
				if(photo_transform)
					flat.blend_camera_layer(rc_overlays[rc_i], rc_overlays[rc_i+1], rc_overlays[rc_i+2] + 2 - flatX1, rc_overlays[rc_i+3] + 2 - flatY1)
				else
					flat.Blend(rc_overlays[rc_i], rc_overlays[rc_i+1], rc_overlays[rc_i+2] + 2 - flatX1, rc_overlays[rc_i+3] + 2 - flatY1)

		if(no_anim)
			. = icon(flat, "", SOUTH, FLAT_ICON_FIRST_FRAME, FALSE)
		else
			. = icon(flat, "", SOUTH)
		if(layer_offsets)
			layer_pose = pose
			pose = null
	else	//There's no overlays.
		if(!noIcon)
			SET_SELF(.)
			if(photo_transform)
				var/icon/base_icon = .
				icon_offsets["x"] = A.icon_w
				icon_offsets["y"] = A.icon_z
				pivot_x = base_icon.Width() / 2 - A.icon_w
				pivot_y = base_icon.Height() / 2 - A.icon_z

	// Маска погружения действует один раз на собранный спрайт до его общего преобразования.
	if(photo_transform && photo_immersion && .)
		var/icon/subject_icon = .
		subject_icon.apply_camera_immersion(photo_immersion, icon_offsets, pivot_x, pivot_y, layer_pose, A.appearance_flags & PIXEL_SCALE, photo_transform)
	if(pose && .)
		. = call(photo_transform)(., pose, icon_offsets, pivot_x, pivot_y, A.appearance_flags & PIXEL_SCALE)

	//Clear defines
	#undef flatX1
	#undef flatX2
	#undef flatY1
	#undef flatY2
	#undef addX1
	#undef addX2
	#undef addY1
	#undef addY2

	#undef INDEX_X_LOW
	#undef INDEX_X_HIGH
	#undef INDEX_Y_LOW
	#undef INDEX_Y_HIGH

	#undef FLAT_ICON_FIRST_FRAME
	#undef BLANK
	#undef SET_SELF

	// Книга недатумных аллокаций: сборка плоской иконки - крупнейший известный аллокатор,
	// который не создаёт ни одного датума и потому невидим переписи. Считается ТОЛЬКО
	// внешний вызов (start): рекурсия по вложенным оверлеям - это та же одна иконка.
	if(start)
		note_flat_icon_built(.)

/**
 * Записать собранную плоскую иконку в книгу недатумных аллокаций.
 *
 * Размер спрашивается у самой иконки: одна иконка манекена во весь рост стоит сотни
 * маленьких, и число вызовов без пикселей врёт.
 *
 * Учёт стоит в хвосте getFlatIcon, а выходы посреди прока зовут этот прок сами (выход по
 * оверлею ниже -1000). Мимо учёта проходит ровно один путь - ранний выход на невидимом
 * атоме (alpha <= 0), отдающий пустую заготовку 32x32. Недосчёт назван здесь намеренно:
 * молчаливый он был бы неотличим от честного нуля.
 */
/proc/note_flat_icon_built(icon/built)
	note_nondatum_alloc(NONDATUM_LEDGER_ICONS)
	if(!isicon(built))
		return
	note_nondatum_alloc(NONDATUM_LEDGER_ICON_PIXELS, built.Width() * built.Height())

/proc/getIconMask(atom/A)//By yours truly. Creates a dynamic mask for a mob/whatever. /N
	var/icon/alpha_mask = new(A.icon,A.icon_state)//So we want the default icon and icon state of A.
	for(var/V in A.overlays)//For every image in overlays. var/image/I will not work, don't try it.
		var/image/I = V
		if(I.layer>A.layer)
			continue//If layer is greater than what we need, skip it.
		var/icon/image_overlay = new(I.icon,I.icon_state)//Blend only works with icon objects.
		//Also, icons cannot directly set icon_state. Slower than changing variables but whatever.
		alpha_mask.Blend(image_overlay,ICON_OR)//OR so they are lumped together in a nice overlay.
	return alpha_mask//And now return the mask.

/mob/proc/AddCamoOverlay(atom/A)//A is the atom which we are using as the overlay.
	var/icon/opacity_icon = new(A.icon, A.icon_state)//Don't really care for overlays/underlays.
	//Now we need to culculate overlays+underlays and add them together to form an image for a mask.
	var/icon/alpha_mask = getIconMask(src)//getFlatIcon(src) is accurate but SLOW. Not designed for running each tick. This is also a little slow since it's blending a bunch of icons together but good enough.
	opacity_icon.AddAlphaMask(alpha_mask)//Likely the main source of lag for this proc. Probably not designed to run each tick.
	opacity_icon.ChangeOpacity(0.4)//Front end for MapColors so it's fast. 0.5 means half opacity and looks the best in my opinion.
	for(var/i=0,i<5,i++)//And now we add it as overlays. It's faster than creating an icon and then merging it.
		var/image/I = image("icon" = opacity_icon, "icon_state" = A.icon_state, "layer" = layer+0.8)//So it's above other stuff but below weapons and the like.
		switch(i)//Now to determine offset so the result is somewhat blurred.
			if(1)
				I.pixel_x--
			if(2)
				I.pixel_x++
			if(3)
				I.pixel_y--
			if(4)
				I.pixel_y++
		add_overlay(I)//And finally add the overlay.

/proc/getHologramIcon(icon/A, safety = TRUE)//If safety is on, a new icon is not created.
	var/icon/flat_icon = safety ? A : new(A)//Has to be a new icon to not constantly change the same icon.
	flat_icon.ColorTone(rgb(125,180,225))//Let's make it bluish.
	flat_icon.ChangeOpacity(0.5)//Make it half transparent.
	var/icon/alpha_mask = new('icons/effects/effects.dmi', "scanline")//Scanline effect.
	flat_icon.AddAlphaMask(alpha_mask)//Finally, let's mix in a distortion effect.
	return flat_icon

/proc/getPAIHologramIcon(icon/A, safety = TRUE)
	var/icon/flat_icon = safety? A : new(A)
	flat_icon.SetIntensity(0.75, 1, 0.75)
	flat_icon.ChangeOpacity(0.7)
	var/icon/alpha_mask = new('icons/effects/effects.dmi', "scanlineslow")//Scanline effect.
	flat_icon.AddAlphaMask(alpha_mask)//Finally, let's mix in a distortion effect.
	return flat_icon

//What the mob looks like as animated static
//By vg's ComicIronic
/proc/getStaticIcon(icon/A, safety = TRUE)
	var/icon/flat_icon = safety ? A : new(A)
	flat_icon.Blend(rgb(255,255,255))
	flat_icon.BecomeAlphaMask()
	var/icon/static_icon = icon('icons/effects/effects.dmi', "static_base")
	static_icon.AddAlphaMask(flat_icon)
	return static_icon

//What the mob looks like as a pitch black outline
//By vg's ComicIronic
/proc/getBlankIcon(icon/A, safety=1)
	var/icon/flat_icon = safety ? A : new(A)
	flat_icon.Blend(rgb(255,255,255))
	flat_icon.BecomeAlphaMask()
	var/icon/blank_icon = new/icon('icons/effects/effects.dmi', "blank_base")
	blank_icon.AddAlphaMask(flat_icon)
	return blank_icon


//Dwarf fortress style icons based on letters (defaults to the first letter of the Atom's name)
//By vg's ComicIronic
/proc/getLetterImage(atom/A, letter= "", uppercase = 0)
	if(!A)
		return

	var/icon/atom_icon = new(A.icon, A.icon_state)

	if(!letter)
		letter = A.name[1]
		if(uppercase == 1)
			letter = uppertext(letter)
		else if(uppercase == -1)
			letter = lowertext(letter)

	var/image/text_image = new(loc = A)
	text_image.maptext = MAPTEXT("<span style='font-size: 24pt'>[letter]</span>")
	text_image.pixel_x = 7
	text_image.pixel_y = 5
	qdel(atom_icon)
	return text_image

GLOBAL_LIST_EMPTY(friendly_animal_types)

// Pick a random animal instead of the icon, and use that instead
/proc/getRandomAnimalImage(atom/A)
	if(!GLOB.friendly_animal_types.len)
		for(var/T in typesof(/mob/living/simple_animal))
			var/mob/living/simple_animal/SA = T
			if(initial(SA.gold_core_spawnable) == FRIENDLY_SPAWN)
				GLOB.friendly_animal_types += SA


	var/mob/living/simple_animal/SA = pick(GLOB.friendly_animal_types)

	var/icon = initial(SA.icon)
	var/icon_state = initial(SA.icon_state)

	var/image/final_image = image(icon, icon_state=icon_state, loc = A)

	if(ispath(SA, /mob/living/simple_animal/butterfly))
		final_image.color = rgb(rand(0,255), rand(0,255), rand(0,255))

	// For debugging
	final_image.text = initial(SA.name)
	return final_image

//Interface for using DrawBox() to draw 1 pixel on a coordinate.
//Returns the same icon specifed in the argument, but with the pixel drawn
/proc/DrawPixel(icon/I,colour,drawX,drawY)
	if(!I)
		return FALSE

	var/Iwidth = I.Width()
	var/Iheight = I.Height()

	if(drawX > Iwidth || drawX <= 0)
		return FALSE
	if(drawY > Iheight || drawY <= 0)
		return FALSE

	I.DrawBox(colour,drawX, drawY)
	return I


//Interface for easy drawing of one pixel on an atom.
/atom/proc/DrawPixelOn(colour, drawX, drawY)
	var/icon/I = new(icon)
	var/icon/J = DrawPixel(I, colour, drawX, drawY)
	if(J) //Only set the icon if it succeeded, the icon without the pixel is 1000x better than a black square.
		icon = J
		return J
	return FALSE

/// Собирает многодирекционную плоскую иконку по уже существующему атому: по кадру
/// на каждую дирекцию из show_dirs, с выравниванием кадров по общему размеру.
/// Вынесено из get_flat_human_icon, чтобы фото манифеста можно было снимать прямо
/// с настоящего моба, минуя постройку и экипировку манекена.
///
/// force_dir - снимать не с самого атома, а с копии его внешности с принудительной
/// дирекцией. У живого моба dir произвольный, а getFlatIcon предпочитает
/// собственную дирекцию цели запрошенной: без копии фас и профиль вышли бы двумя
/// одинаковыми кадрами. Манекену это не нужно - он всегда смотрит на юг.
///
/// snapshot_appearance - снятая заранее внешность вместо живого атома: /appearance неизменяем и рефкаунтится.
/proc/build_flat_multidir_icon(atom/subject, list/show_dirs = GLOB.cardinals, no_anim = FALSE, force_dir = FALSE, snapshot_appearance = null)
	if(isnull(snapshot_appearance) && QDELETED(subject))
		return icon('icons/effects/effects.dmi', "nothing")

	// Внешность снимается один раз до цикла: между дирекциями прок уступает тик, и
	// живой моб успел бы повернуться, переодеться или лечь - кадры разъехались бы.
	var/frozen_appearance = snapshot_appearance
	if(isnull(frozen_appearance) && force_dir)
		frozen_appearance = subject.appearance

	var/icon/out_icon
	var/list/good_partials = list()
	var/list/good_dirs = list()
	var/max_w = 0
	var/max_h = 0
	for(var/photo_dir in show_dirs)
		// Один getFlatIcon гуманоида со всеми оверлеями стоит десятки миллисекунд, а
		// дирекций тут до четырёх - без выхода наружу вся генерация уходила одним
		// неразрывным куском. В прод-раунде очередь фото манифеста давала блоки по
		// 130-450 мс, то есть рвала тик в три-девять раз.
		CHECK_TICK
		var/icon/partial
		// try/catch, а не проверка результата: отказ крупной непрерывной аллокации внутри
		// getFlatIcon приходит рантаймом в /icon/New() и без перехвата рвёт весь стек до
		// самого МК. Именно так умер раунд 10088 (23.08) - см. code/__HELPERS/icon_alloc_guard.dm.
		try
			if(isnull(frozen_appearance))
				partial = getFlatIcon(subject, defdir = photo_dir, no_anim = no_anim)
			else
				var/image/dir_snapshot = new
				dir_snapshot.appearance = frozen_appearance
				dir_snapshot.dir = photo_dir
				partial = getFlatIcon(dir_snapshot, defdir = photo_dir, no_anim = no_anim)
		catch(var/exception/icon_error)
			// Не continue прямо отсюда: выход управлением из catch наружу в цикл в кодовой
			// базе нигде не встречается, а проверка ниже и так отбрасывает пустой кадр.
			partial = null
			note_icon_alloc_failure("многодирекционный кадр [subject ? "[subject.type]" : "снапшот внешности"], дирекция [photo_dir]", icon_error)
		if(!istype(partial, /icon) || !partial.Width() || !partial.Height())
			continue
		good_partials += partial
		good_dirs += photo_dir
		var/partial_width = partial.Width()
		var/partial_height = partial.Height()
		if(partial_width > max_w)
			max_w = partial_width
		if(partial_height > max_h)
			max_h = partial_height

	if(length(good_dirs))
		out_icon = new /icon()
		for(var/i = 1 to length(good_dirs))
			var/photo_dir = good_dirs[i]
			var/icon/slot = good_partials[i]
			if(slot.Width() != max_w || slot.Height() != max_h)
				var/icon/padded = new /icon(slot)
				padded.Crop(1, 1, max_w, max_h)
				slot = padded
			try
				out_icon.Insert(slot, dir = photo_dir, frame = 1, delay = 0)
			catch(var/exception/e)
				stack_trace("build_flat_multidir_icon: Insert failed for dir=[photo_dir] ([e])")
	if(!out_icon || !out_icon.Width())
		out_icon = icon('icons/effects/effects.dmi', "nothing")
	return out_icon

/// Bounded cache for /proc/get_flat_human_icon — was unbounded var/static, leaked
/// for the whole round when many distinct outfits/keys were rendered. Trim 25%
/// (oldest entries) when over the cap.
GLOBAL_LIST_EMPTY(humanoid_icon_cache)
/// Soft cap on humanoid_icon_cache size. Each entry holds a multi-dir flat icon,
/// so the per-entry footprint is non-trivial — keep this modest.
#define HUMANOID_ICON_CACHE_MAX 256

/// Манекен с внешностью из префов в одежде профессии или аутфита, готовый к снимку.
/// null, если манекен удалили, пока прок уступал тик. Отпускать через release_human_preview_dummy().
/proc/dress_human_preview_dummy(datum/job/J, datum/preferences/prefs, dummy_key, outfit_override = null)
	// regenerate = FALSE: манекен всё равно переодевается прямо ниже и трижды
	// перерисовывается, так что штатный regenerate_icons() на входе - выброшенная работа.
	var/mob/living/carbon/human/dummy/body = generate_or_wait_for_human_dummy(dummy_key, regenerate = FALSE)

	// copy_to тянет за собой set_species с полной пересборкой конечностей и органов, equip
	// спавнит весь комплект аутфита, а тройка update_* перерисовывает моба. В прод-раунде этот
	// блок мерился в 120-190 мс при потолке тика в 12, поэтому между шагами прок уступает тик.
	// Манекен на это время остаётся занятым, остальные вызывающие ждут его на in_use.
	if(prefs)
		prefs.copy_to(body,TRUE,FALSE)
		CHECK_TICK
	// Закрытие интерфейса может удалить манекен, пока генерация уступает тик.
	if(QDELETED(body))
		return null
	if(J)
		J.equip(body, TRUE, FALSE, outfit_override = outfit_override)
		CHECK_TICK
	else if (outfit_override)
		body.equipOutfit(outfit_override,visualsOnly = TRUE)
		CHECK_TICK
	if(QDELETED(body))
		return null

	// Синхронизация превью моба, без этого именно эти части почему-то ломает. Костыль.
	body.update_body(update_genitals = TRUE)
	body.update_hair()
	body.update_mutations_overlay()
	CHECK_TICK
	if(QDELETED(body))
		return null
	return body

/proc/release_human_preview_dummy(mob/living/carbon/human/dummy/body, dummy_key)
	if(dummy_key)
		// Пока манекен был занят, его могли удалить и заменить в том же слоте.
		if(GLOB.human_dummy_list[dummy_key] == body)
			unset_busy_human_dummy(dummy_key)
	else
		qdel(body)

/// Внешность одетого манекена лицом на юг: её рисует клиент, без сведения в плоскую иконку.
/// Слои свечения вырезаны: без освещения маски свечения и их чёрные блокеры легли бы пятнами поверх.
/proc/get_human_preview_appearance(datum/job/J, datum/preferences/prefs, dummy_key, outfit_override = null)
	var/mob/living/carbon/human/dummy/body = dress_human_preview_dummy(J, prefs, dummy_key, outfit_override)
	if(!body)
		return null
	var/mutable_appearance/snapshot = new(body)
	release_human_preview_dummy(body, dummy_key)
	snapshot.setDir(SOUTH)
	snapshot.transform = matrix()
	snapshot.pixel_x = 0
	snapshot.pixel_y = 0
	var/list/visible_overlays = list()
	for(var/mutable_appearance/part as anything in snapshot.overlays)
		if(part.plane != EMISSIVE_PLANE)
			visible_overlays += part
	snapshot.overlays = visible_overlays
	var/list/visible_underlays = list()
	for(var/mutable_appearance/part as anything in snapshot.underlays)
		if(part.plane != EMISSIVE_PLANE)
			visible_underlays += part
	snapshot.underlays = visible_underlays
	return snapshot

//For creating consistent icons for human looking simple animals
/proc/get_flat_human_icon(icon_id, datum/job/J, datum/preferences/prefs, dummy_key, showDirs = GLOB.cardinals, outfit_override = null, no_anim = FALSE)
	if(!icon_id || !GLOB.humanoid_icon_cache[icon_id])
		var/mob/living/carbon/human/dummy/body = dress_human_preview_dummy(J, prefs, dummy_key, outfit_override)
		if(!body)
			return icon('icons/effects/effects.dmi', "nothing")

		// Снимок переживает удаление манекена между кадрами. Дирекцию сохраняем:
		// манекен смотрит на юг, и getFlatIcon сам возьмёт запрошенную.
		var/icon/out_icon = build_flat_multidir_icon(body, showDirs, no_anim, snapshot_appearance = body.appearance)

		// Без ключа кэшировать нечего: запись легла бы под индекс null, куда ни один
		// lookup не придёт, зато вытесняла бы настоящие записи при переполнении.
		if(icon_id)
			GLOB.humanoid_icon_cache[icon_id] = out_icon
			if(length(GLOB.humanoid_icon_cache) > HUMANOID_ICON_CACHE_MAX)
				GLOB.humanoid_icon_cache.Cut(1, (HUMANOID_ICON_CACHE_MAX / 4) + 1) // Evict oldest 25%
		release_human_preview_dummy(body, dummy_key)
		return out_icon
	else
		return GLOB.humanoid_icon_cache[icon_id]

//Hook, override to run code on- wait this is images
//Images have dir without being an atom, so they get their own definition.
//Lame.
/image/proc/setDir(newdir)
	dir = newdir

GLOBAL_LIST_INIT(freon_color_matrix, list("#2E5E69", "#60A2A8", "#A1AFB1", rgb(0,0,0)))

/obj/proc/make_frozen_visual()
	// Used to make the frozen item visuals for Freon.
	if(resistance_flags & FREEZE_PROOF)
		return
	if(!(obj_flags & FROZEN))
		name = "frozen [name]"
		add_atom_colour(GLOB.freon_color_matrix, TEMPORARY_COLOUR_PRIORITY)
		alpha -= 25
		obj_flags |= FROZEN

//Assumes already frozed
/obj/proc/make_unfrozen()
	if(obj_flags & FROZEN)
		name = replacetext(name, "frozen ", "")
		remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, GLOB.freon_color_matrix)
		alpha += 25
		obj_flags &= ~FROZEN

/// Save file used in icon2base64. Lazy-initialized on first use rather than at
/// world-load time so we can pick a unique per-instance path: Windows holds file
/// locks on `tmp/dummySave.sav` for a brief window after a DD process exits, and
/// a back-to-back restart (e.g. CI dm-test reruns) would inherit the locked file
/// and stale `.lk`, causing every icon2base64 call to runtime out for the round.
/// The unique suffix per instance sidesteps the contention entirely.
GLOBAL_DATUM(dummySave, /savefile)
/// Path that GLOB.dummySave currently points at. Tracked so the fallback in
/// icon2base64 can swap to a fresh path on write failures.
GLOBAL_VAR(dummy_save_path)


/// Generate a filename for this asset
/// The same asset will always lead to the same asset name
/// (Generated names do not include file extention.)
/proc/generate_asset_name(file)
	return "asset.[md5(fcopy_rsc(file))]"

/// Like generate_asset_name(), but also returns the rsc reference and the rsc file hash so
/// that callers don't have to hash the file twice (once here for the name, once again inside
/// asset_cache_item). Pass the result of get_icon_dmi_path() in dmi_file_path to use the
/// cheap md5(rsc_ref) path; otherwise we fall back to md5asfile() for icons that may have
/// been modified after compile time and need the http://www.byond.com/forum/post/2611357 workaround.
/proc/generate_and_hash_rsc_file(file, dmi_file_path)
	var/rsc_ref = fcopy_rsc(file)
	var/hash
	if(dmi_file_path)
		hash = md5(rsc_ref)
	else
		hash = md5asfile(rsc_ref)
	return list(rsc_ref, hash, "asset.[hash]")

/// Returns TRUE if the given text looks like a path to a compiled .dmi file under icons/.
/proc/is_valid_dmi_file(icon_path)
	if(!istext(icon_path) || !length(icon_path))
		return FALSE
	return findtextEx(icon_path, "icons/") && copytext(icon_path, -4) == ".dmi"

/// Memoised cache for /proc/get_icon_dmi_path, keyed by "[resolved icon file]". Only populated
/// for file-backed icons and text paths (both immutable / stable identities); runtime /icon
/// datums are NOT cached because they all stringify to "/icon" and would collide. An empty
/// string is stored as the "no valid dmi path" sentinel so negatives are cached too.
GLOBAL_LIST_EMPTY(icon_dmi_path_cache)
/// Soft cap on icon_dmi_path_cache (bounded by distinct DMIs in practice; capped defensively).
#define ICON_DMI_PATH_CACHE_MAX 4096

/// Given an icon object, dmi file path, atom, image, or mutable_appearance,
/// attempts to find an associated dmi file path (e.g. "icons/path/to/file.dmi").
/// /icon objects represent both compile-time icons in the rsc and dynamic ones generated at runtime.
/// Stringifying an rsc reference returns the dmi path ONLY if the icon is an unchanged compile-time dmi.
/// Returns the path string on success, null otherwise.
/proc/get_icon_dmi_path(icon/icon)
	if(isatom(icon) || istype(icon, /image) || istype(icon, /mutable_appearance))
		var/atom/atom_icon = icon
		icon = atom_icon.icon

	// Resolve from cache for the stable-identity cases. Runtime /icon datums ("[icon]" == "/icon")
	// are intentionally excluded — their stringification collides across all of them.
	var/cache_key
	if((isicon(icon) && isfile(icon)) || istext(icon))
		cache_key = "[icon]"
		var/cached = GLOB.icon_dmi_path_cache[cache_key]
		if(!isnull(cached))
			return (cached == "") ? null : cached

	var/icon_path = null

	if(isicon(icon) && isfile(icon))
		// Compile-time dmi icons pass both isicon() and isfile().
		// Stringifying their text_ref locate gives back the source path directly.
		var/icon_ref = text_ref(icon)
		icon_path = "[locate(icon_ref)]"

	else if(isicon(icon) && "[icon]" == "/icon")
		// Runtime /icon datums aren't files themselves but they reference one.
		// If the underlying file is a compile-time dmi, fcopy_rsc → text_ref → locate
		// resolves back to "icons/path/to/file.dmi".
		var/rsc_ref = fcopy_rsc(icon)
		var/icon_ref = text_ref(rsc_ref)
		icon_path = "[locate(icon_ref)]"

	else if(istext(icon))
		var/rsc_ref = fcopy_rsc(icon)
		var/rsc_ref_ref = text_ref(rsc_ref)
		icon_path = "[locate(rsc_ref_ref)]"

	if(is_valid_dmi_file(icon_path))
		if(cache_key)
			GLOB.icon_dmi_path_cache[cache_key] = icon_path
			if(length(GLOB.icon_dmi_path_cache) > ICON_DMI_PATH_CACHE_MAX)
				GLOB.icon_dmi_path_cache.Cut(1, (ICON_DMI_PATH_CACHE_MAX / 4) + 1)
		return icon_path

	if(cache_key)
		GLOB.icon_dmi_path_cache[cache_key] = "" // negative cache
		if(length(GLOB.icon_dmi_path_cache) > ICON_DMI_PATH_CACHE_MAX)
			GLOB.icon_dmi_path_cache.Cut(1, (ICON_DMI_PATH_CACHE_MAX / 4) + 1)
	return null

/**
  * Converts an icon to base64. Operates by putting the icon in the iconCache savefile,
  * exporting it as text, and then parsing the base64 from that.
  * (This relies on byond automatically storing icons in savefiles as base64)
  */
/proc/icon2base64(icon/icon)
	if (!isicon(icon))
		return FALSE

	if(!GLOB.dummySave)
		GLOB.dummy_save_path = "tmp/dummySave_[rand(1, 99999999)].sav"
		GLOB.dummySave = new /savefile(GLOB.dummy_save_path)

	var/iconData

	try
		WRITE_FILE(GLOB.dummySave["dummy"], icon)
		iconData = GLOB.dummySave.ExportText("dummy")
	catch(var/exception/e)
		// Mid-round failure on a path we picked at random. Pick another and retry
		// once — if that also fails the savefile subsystem is genuinely broken and
		// we surface a runtime so it's noticed.
		var/fallback_path = "tmp/dummySave_[rand(1, 99999999)].sav"
		stack_trace("icon2base64(): dummy savefile cache failed ([e]). Switching to [fallback_path].")
		try
			GLOB.dummySave = new /savefile(fallback_path)
			GLOB.dummy_save_path = fallback_path
			WRITE_FILE(GLOB.dummySave["dummy"], icon)
			iconData = GLOB.dummySave.ExportText("dummy")
		catch(var/exception/retry_error)
			stack_trace("icon2base64(): dummy savefile fallback also failed ([retry_error])")
			return FALSE

	if(!istext(iconData))
		return FALSE
	var/list/partial = splittext(iconData, "{")
	if(!islist(partial) || length(partial) < 2)
		return FALSE
	return replacetext(copytext_char(partial[2], 3, -5), "\n", "")

/// Converts an icon to base64 after optional integer upscale to improve browser rendering.
/proc/icon2base64_scaled(icon/icon, scale = 1)
	if (!isicon(icon))
		return FALSE

	var/icon/to_encode = icon
	if (isnum(scale) && scale > 1)
		try
			var/width = icon.Width()
			var/height = icon.Height()
			if(!isnum(width) || !isnum(height) || width <= 0 || height <= 0)
				return icon2base64(icon)
			to_encode = new(icon)
			to_encode.Scale(round(width * scale), round(height * scale))
		catch(var/exception/e)
			stack_trace("icon2base64_scaled(): failed to scale icon ([e]); falling back to unscaled encoding.")
			return icon2base64(icon)

	return icon2base64(to_encode)

/**
 * Generate an asset for the given icon (or the icon of the given appearance for `thing`)
 * and send it to any clients in `target`.
 *
 * Arguments:
 * * thing - either an /icon, or an object with an appearance (atom, image, mutable_appearance).
 * * target - either a /client, a mob with a client, or a list of those. world means GLOB.clients.
 * * icon_state - force a particular icon_state for the icon to be used.
 * * dir - force a particular dir.
 * * frame - which frame of the icon_state's animation to use.
 * * moving - whether to use a moving state for the given icon.
 * * sourceonly - if TRUE, only generate the asset and return its url instead of an <img> tag.
 */
/// Bounded result cache for /proc/icon2html. Maps a stable input signature
/// ("[icon file]|[icon_state]|[dir]|[frame]|[moving]") to list(asset_name, html, url),
/// letting repeat calls skip the whole get_icon_dmi_path / fcopy_rsc / md5 / icon()
/// pipeline — only the (cheap) per-target send_assets still runs. Not used for runtime
/// /icon datums (unstable GC-reused refs), raw files, or humans (the Insert() workaround
/// path mutates the icon and forces the slow hash anyway).
GLOBAL_LIST_EMPTY(icon2html_result_cache)
/// Soft cap on icon2html_result_cache entries. Each entry is three short strings.
#define ICON2HTML_RESULT_CACHE_MAX 2048

/// Registers a single-frame icon as a png asset, sends it to targets and returns the asset name.
/proc/register_icon_asset(icon/single_frame, icon_path, list/targets)
	// Hash the rsc file once and reuse the hash inside register_asset to skip the second
	// md5 pass. A non-null dmi_file_path selects the cheap md5(rsc_ref) path.
	var/list/name_and_ref = generate_and_hash_rsc_file(single_frame, icon_path)
	var/rsc_ref = name_and_ref[1]
	var/file_hash = name_and_ref[2]
	var/key = "[name_and_ref[3]].png"

	if(!SSassets.cache[key])
		SSassets.transport.register_asset(key, rsc_ref, file_hash, icon_path)
	for (var/client_target as anything in targets)
		SSassets.transport.send_assets(client_target, key)
	return key

/proc/icon2html(atom/thing, client/target, icon_state, dir = SOUTH, frame = 1, moving = FALSE, sourceonly = FALSE)
	if (!thing)
		return
	// Lag switch: icon2html from verbs (examine etc.) does icon work + asset push per call
	if(SSlag_switch.measures[DISABLE_USR_ICON2HTML] && usr && !HAS_TRAIT(usr, TRAIT_BYPASS_MEASURES))
		return

	if (!target)
		return
	if (target == world)
		target = GLOB.clients

	var/list/targets
	if (!islist(target))
		targets = list(target)
	else
		targets = target
	if (!length(targets))
		return

	var/icon/icon2collapse = thing

	// --- Result-cache fast path -----------------------------------------------
	// icon2html renders ONLY thing's base icon/icon_state (overlays are not flattened),
	// so the resulting asset is a pure function of (icon file, icon_state, dir, frame,
	// moving). Cache that mapping and short-circuit before any of the expensive work.
	// Humans are cacheable too — the ishuman path below just Insert()s the same base
	// icon/state and forces dir = SOUTH, so its output is still that pure function.
	var/cache_key
	if (!isicon(thing) && !isfile(thing))
		var/atom/cache_atom = thing
		var/atom_icon = cache_atom.icon
		if (atom_icon && !istype(atom_icon, /icon))
			var/resolved_state = icon_state
			if (isnull(resolved_state))
				resolved_state = cache_atom.icon_state
				if (!(resolved_state in cached_icon_states(atom_icon, 1)))
					resolved_state = "[initial(cache_atom.icon_state)]"
			// ishuman forces dir = SOUTH for rendering, so fold that into the key.
			var/resolved_dir = ishuman(thing) ? SOUTH : (isnull(dir) ? cache_atom.dir : dir)
			cache_key = "[atom_icon]|[resolved_state]|[resolved_dir]|[frame]|[moving]"
			var/list/cache_hit = GLOB.icon2html_result_cache[cache_key]
			if (cache_hit)
				if (SSassets.cache[cache_hit[1]])
					for (var/client_target in targets)
						SSassets.transport.send_assets(client_target, cache_hit[1])
					return sourceonly ? cache_hit[3] : cache_hit[2]
				// Asset was evicted from SSassets — drop the stale entry and regenerate.
				GLOB.icon2html_result_cache -= cache_key
	// --------------------------------------------------------------------------

	// If the source icon resolves to an unchanged compile-time dmi we can later use the
	// cheap md5(rsc_ref) hash path inside asset_cache_item instead of md5asfile().
	var/icon_path = get_icon_dmi_path(thing)

	if (!isicon(icon2collapse))
		if (isfile(thing)) //special snowflake
			var/list/name_and_ref = generate_and_hash_rsc_file(thing, icon_path)
			var/rsc_ref = name_and_ref[1]
			var/file_hash = name_and_ref[2]
			var/name = sanitize_filename("[name_and_ref[3]].png")
			if (!SSassets.cache[name])
				SSassets.transport.register_asset(name, rsc_ref, file_hash, icon_path)
			for (var/thing2 in targets)
				SSassets.transport.send_assets(thing2, name)
			if(sourceonly)
				return SSassets.transport.get_asset_url(name)
			return "<img class='icon icon-misc' src='[SSassets.transport.get_asset_url(name)]'>"

		var/atom/A = thing
		icon2collapse = A.icon
		if (isnull(icon_state))
			icon_state = A.icon_state
			// Через мемоизированный список: сырой icon_states() заново разбирает весь
			// лист, а у крупных (борговский widerobot.dmi - мегабайт на 364 стейта)
			// это и есть основная цена холодного промаха кэша icon2html.
			if (!(icon_state in cached_icon_states(icon2collapse, 1)))
				icon_state = initial(A.icon_state)
				if (isnull(dir))
					dir = initial(A.dir)

		if (isnull(dir))
			dir = A.dir

		if (ishuman(thing)) // Shitty workaround for a BYOND issue.
			var/icon/temp = icon2collapse
			icon2collapse = icon()
			icon2collapse.Insert(temp, dir = SOUTH)
			dir = SOUTH
			// Insert() rewrites the icon's pixels — the result is no longer associated
			// with the original compile-time DMI in any reliable way, so the cheap
			// md5(rsc_ref) path can't be trusted here. Force the md5asfile() fallback.
			icon_path = null
	else
		if (isnull(dir))
			dir = SOUTH
		if (isnull(icon_state))
			icon_state = ""

	icon2collapse = icon(icon2collapse, icon_state, dir, frame, moving)
	// Книга недатумных аллокаций: сюда доезжает только ХОЛОДНЫЙ промах кэша - попадание
	// вернулось выше, ещё до всей этой цепочки. Именно промахи и стоят памяти.
	note_flat_icon_built(icon2collapse)

	var/key = register_icon_asset(icon2collapse, icon_path, targets)
	var/asset_url = SSassets.transport.get_asset_url(key)
	var/result_html = "<img class='icon icon-[icon_state]' src='[asset_url]'>"

	if(cache_key)
		GLOB.icon2html_result_cache[cache_key] = list(key, result_html, asset_url)
		if(length(GLOB.icon2html_result_cache) > ICON2HTML_RESULT_CACHE_MAX)
			GLOB.icon2html_result_cache.Cut(1, (ICON2HTML_RESULT_CACHE_MAX / 4) + 1) // Evict oldest 25%

	if(sourceonly)
		return asset_url
	return result_html

/// Bounded cache for /proc/icon2base64html — was unbounded var/static, accreted
/// every distinct (icon, icon_state) pair seen this round. Trim 25% over cap.
GLOBAL_LIST_EMPTY(bicon_cache)
/// Soft cap on bicon_cache entries. Entries are short base64 strings so this can
/// be larger than HUMANOID_ICON_CACHE_MAX.
#define BICON_CACHE_MAX 2048

/proc/icon2base64html(thing, sourceonly = FALSE)
	if (!thing)
		return
	if (isicon(thing))
		// /icon datums have unstable refs due to GC reuse — skip cache, always encode
		var/icon_base64 = icon2base64(thing)
		if(!icon_base64)
			return
		if(sourceonly)
			return icon_base64
		return "<img class='icon icon-misc' src='data:image/png;base64,[icon_base64]'>"

	// Для пути типа используем базовую иконку без создания экземпляра атома.
	var/atom/A = thing
	var/from_type = ispath(thing, /atom)
	var/atom_icon = from_type ? initial(A.icon) : A.icon
	var/atom_icon_state = from_type ? initial(A.icon_state) : A.icon_state
	// Рантайм-иконка стрингифицируется в "/icon" одинаково для любой динамической, поэтому
	// ключ обходил это через REF(). Но REF() - индекс в таблице BYOND, и он переиспользуется
	// после сборки мусора: собранная иконка отдаёт слот следующей, ключ совпадает, и панель
	// показывает картинку совсем другой вещи. Кэш глобальный и живёт весь раунд, промах не
	// самоисправляется. Файловые иконки стрингифицируются в свой dmi-путь и стабильны -
	// кэшируются как раньше; динамические собираются заново, их единицы.
	var/cacheable = atom_icon && !istype(atom_icon, /icon)
	var/key = cacheable ? "[atom_icon]:[atom_icon_state]" : null
	var/icon_base64 = cacheable ? GLOB.bicon_cache[key] : null

	if (!icon_base64) // Doesn't exist, make it.
		var/icon/I = icon(atom_icon, atom_icon_state, SOUTH, 1)
		if (ishuman(thing)) // Shitty workaround for a BYOND issue.
			var/icon/temp = I
			I = icon()
			I.Insert(temp, dir = SOUTH)
		icon_base64 = icon2base64(I)
		if(!icon_base64)
			return
		if(cacheable)
			GLOB.bicon_cache[key] = icon_base64
			if(length(GLOB.bicon_cache) > BICON_CACHE_MAX)
				GLOB.bicon_cache.Cut(1, (BICON_CACHE_MAX / 4) + 1) // Evict oldest 25%

	if(sourceonly)
		return icon_base64
	return "<img class='icon icon-[atom_icon_state]' src='data:image/png;base64,[icon_base64]'>"

//Costlier version of icon2html() that uses getFlatIcon() to account for overlays, underlays, etc. Use with extreme moderation, ESPECIALLY on mobs.
/proc/costly_icon2html(thing, target, sourceonly = FALSE)
	if (!thing)
		return

	if (isicon(thing))
		return icon2html(thing, target)

	if (!target)
		return

	var/atom/A = thing
	var/appearance_key = "\ref[A.appearance]"

	// Full result cache: skip getFlatIcon + icon() + md5 pipeline on repeat calls.
	// Caches list(asset_key, html, url, appearance) keyed on appearance ref.
	//
	// Четвёртый элемент - сам аппиранс, и он там не для чтения. Таблица аппирансов
	// рефкаунтится: как только последняя ссылка ушла, слот достаётся следующему аппирансу,
	// а ключ у нас - строка "\ref[...]", которая этого не замечает. Живая ссылка в записи
	// держит слот занятым ровно столько, сколько живёт запись, поэтому под ключом не может
	// оказаться чужая картинка. Вытеснение отпускает ссылку вместе с записью.
	var/static/list/costly_result_cache = list()
	var/list/cached = costly_result_cache[appearance_key]
	if(cached && length(cached) < 4) // запись из билда до пиннинга - доверять ей нельзя
		cached = null

	if(!cached)
		var/icon/I = getFlatIcon(thing, no_anim = TRUE)
		I = icon(I, "", SOUTH, 1, FALSE)
		var/list/name_and_ref = generate_and_hash_rsc_file(I, null)
		var/rsc_ref = name_and_ref[1]
		var/file_hash = name_and_ref[2]
		var/asset_key = "[name_and_ref[3]].png"
		if(!SSassets.cache[asset_key])
			SSassets.transport.register_asset(asset_key, rsc_ref, file_hash, null)
		var/url = SSassets.transport.get_asset_url(asset_key)
		var/html = "<img class='icon icon-' src='[url]'>"
		cached = list(asset_key, html, url, A.appearance)
		costly_result_cache[appearance_key] = cached
		if(length(costly_result_cache) > 512)
			costly_result_cache.Cut(1, 129) // Evict oldest 25%

	if (target == world)
		target = GLOB.clients
	var/list/targets
	if (!islist(target))
		targets = list(target)
	else
		targets = target
		if (!targets.len)
			return
	for (var/thing2 in targets)
		SSassets.transport.send_assets(thing2, cached[1])

	if(sourceonly)
		return cached[3]
	return cached[2]

/* Gives the result RGB of a RGB string after a matrix transformation. No alpha.
 * Input: rr, rg, rb, gr, gg, gb, br, bg, bb, cr, cg, cb
 * Output: RGB string
 */
/proc/RGBMatrixTransform(list/color, list/cm)
	ASSERT(cm.len >= 9)
	if(cm.len < 12)		// fill in the rest
		for(var/i in 1 to (12 - cm.len))
			cm += 0
	if(!islist(color))
		color = ReadRGB(color)
	color[1] = color[1] * cm[1] + color[2] * cm[2] + color[3] * cm[3] + cm[10] * 255
	color[2] = color[1] * cm[4] + color[2] * cm[5] + color[3] * cm[6] + cm[11] * 255
	color[3] = color[1] * cm[7] + color[2] * cm[8] + color[3] * cm[9] + cm[12] * 255
	return rgb(color[1], color[2], color[3])

/**
 * Helper proc to generate a cutout alpha mask out of an icon.
 *
 * Why is it a helper if it's so simple?
 *
 * Because BYOND's documentation is hot garbage and I don't trust anyone to actually
 * figure this out on their own without sinking countless hours into it. Yes, it's that
 * simple, now enjoy.
 *
 * But why not use filters?
 *
 * Filters do not allow for masks that are not the exact same on every dir. An example of a
 * need for that can be found in [/proc/generate_left_leg_mask()].
 *
 * Arguments:
 * * icon_to_mask - The icon file you want to generate an alpha mask out of.
 * * icon_state_to_mask - The specific icon_state you want to generate an alpha mask out of.
 *
 * Returns an `/icon` that is the alpha mask of the provided icon and icon_state.
 */
/proc/generate_icon_alpha_mask(icon_to_mask, icon_state_to_mask)
	var/icon/mask_icon = icon(icon_to_mask, icon_state_to_mask)
	// I hate the MapColors documentation, so I'll explain what happens here.
	// Basically, what we do here is that we invert the mask by using none of the original
	// colors, and then the fourth group of number arguments is actually the alpha values of
	// each of the original colors, which we multiply by 255 and subtract a value of 255 to the
	// result for the matching pixels, while starting with a base color of white everywhere.
	mask_icon.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 255,255,255,-255, 1,1,1,1)
	return mask_icon
