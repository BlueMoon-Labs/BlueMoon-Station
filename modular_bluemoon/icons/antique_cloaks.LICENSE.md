# Antique Short Cloak, Seecloak and Matron Cloak

The sprites in `obj/clothing/antique_cloaks.dmi` and
`mob/clothing/antique_cloaks.dmi` are adapted from NovaSector/NovaSector,
revision `2c89e0e059a3e2eba3012a8675e690216a17c9dd`:

- [Inventory sprites](https://github.com/NovaSector/NovaSector/blob/2c89e0e059a3e2eba3012a8675e690216a17c9dd/modular_nova/master_files/icons/obj/clothing/neck.dmi)
- [Worn sprites](https://github.com/NovaSector/NovaSector/blob/2c89e0e059a3e2eba3012a8675e690216a17c9dd/modular_nova/master_files/icons/mob/clothing/neck.dmi)
- [Original item definitions and default colors](https://github.com/NovaSector/NovaSector/blob/2c89e0e059a3e2eba3012a8675e690216a17c9dd/modular_nova/master_files/code/modules/clothing/neck/_neck.dm)
- [Original layer configurations](https://github.com/NovaSector/NovaSector/tree/2c89e0e059a3e2eba3012a8675e690216a17c9dd/modular_nova/modules/GAGS/json_configs/neck)

Original states:

- Short Cloak: `shortcloak_fluff`, `shortcloak_base`, `shortcloak_chain`.
- Seecloak: `seecloak_base`, `seecloak_trim`, `seecloak_trim_only`.
- Matron Cloak: `matroncloak_base`, `matroncloak_fluff`, `matroncloak_gem`.

The artwork, four worn directions, layer order and default appearance are
preserved, including the Seecloak variant without the symbol. States are renamed
for BlueMoon's polychromic element. Seecloak's color channels are reordered to
match its layer order (fabric first, trim second). Transparent base states and
previews using the original default colors are added.

Copyright: the respective NovaSector sprite contributors.
Licensed under [Creative Commons Attribution-ShareAlike 3.0 Unported](https://creativecommons.org/licenses/by-sa/3.0/),
as specified in [the upstream README](https://github.com/NovaSector/NovaSector/blob/2c89e0e059a3e2eba3012a8675e690216a17c9dd/README.md#license).
The adapted sprites retain that license.
