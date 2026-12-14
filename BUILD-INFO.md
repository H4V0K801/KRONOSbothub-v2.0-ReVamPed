# Build info: KRONOSbothub v2.0 ReVamPed by AMG

- Version: **v38.14.2-bridge** (2026-12-05)
- Base: Bothub 2.0 by caustic-kronos (upstream commit reference ca18c0c, see `VERSION`), revamped by AMG
- Includes: GWBridge (`bridge/bin/GWBridge.dll`) and GWCA 4.8.10 (`bridge/bin/gwca.dll`, prebuilt from GWToolbox++), hashes also in `bridge/bin/SHA256SUMS`
- Run: `BotsHub.au3` with AutoIt 3.3.16.1+ in 32-bit (x86) mode, as administrator
- Checks on this build: Au3Check not run (no AutoIt where it was built); line-by-line review and a static include/function/variable check against v38.13.7-bridge; needs an in-game test (see CHANGELOG.md v38.14-bridge)

## SHA-256 of every file

| SHA-256 | Size (bytes) | File |
|---|---:|---|
| `aaafc4c94e3be0269d64c814a8a46afce635f4ea5d57e42bf9da57ec9d9a7353` | 205045 | `ANALYSIS.md` |
| `e8567cbed989ad899de79406bcc1869606a6ccb652158069384a78df8740baaa` | 54731 | `BotsHub.au3` |
| `a41aad8ec6979aeb8500aa9181ad874ed945d7ae71992b1fac877dfab49d475d` | 28244 | `CHANGELOG-FIXES.md` |
| `69bb3e79f648413c5a19a238e8d510de9fa13f688280270a0a6d74f074081840` | 122076 | `CHANGELOG.md` |
| `56be385a829c190139426480ac50eeb5ed71520e3e4a8e512ae57dd2682a2522` | 15656 | `CHANGES.md` |
| `e738063e94cb9a81d131514fa20cf03e9368ebdeb1847e3f6b37857ff45bbe5e` | 5600 | `CREDITS.md` |
| `ffd4b3c80339a914e359e8196e414444dcd87f71d9b4a90ec2e0ce351eb3faf1` | 758 | `LICENSE` |
| `1680a9960bbc64d9f35509d49039f9c9857b2a7191310ea9772d191f1ebde5f6` | 17179 | `README.md` |
| `4eb1db6149768ef483476b4b1f76af7d65344b388cde051573bcf96225648205` | 40402 | `TESTING.md` |
| `ca59ea4f110e9196982ae9930cc5ea8456d0d2f0ae48d913303e4bd40bfa4d7e` | 14674 | `VERSION` |
| `81a0d7d09a438b60d2abdb6ac29df85c41b1b061acc35aeff91bb95973cf2a8e` | 130425 | `assets/icon/BotsHub.ico` |
| `c3f5d463ad6c74cafea1a245a7581eb8476c8e5fb40209c1817da3a4490073b9` | 83075 | `assets/icon/BotsHub.png` |
| `91a6cbb62ad9f2e3b4ed15b8b77ce4dabca67901e6e15c2f93fb86d14daf2ef1` | 1254 | `assets/icon/xunlai_chest.bmp` |
| `21f19258f6c0209e48b5893d96ea363440a34e9eea27e40517690bd01a5a2d97` | 3303 | `assets/icon/xunlai_chest.png` |
| `52a434f0de391f6ba9254d9be5055a4533aec8eb93cdeeb675aafa2908e8dcea` | 6413 | `bridge/TESTING.md` |
| `11a21563285f471d85e1fa2e2aa4ff86d0b0cea88560319806b52d4a0dc7bc1d` | 39284 | `bridge/au3/GWBridge.au3` |
| `95e502fa9874a3d5b2cb5cd338519b612a90308aa6497be17bae5c793adb008b` | 3321 | `bridge/au3/GWBridge_BotsHub.au3` |
| `c5a7357a271400b9f9b2936bf45399e27ef3454571e7291eafa0e3c7e6424f88` | 4554 | `bridge/au3/GWBridge_Layout.au3` |
| `fd5fac9bec7c76e87d29a940cd090d2db099214f0f1304cf79ffc43161c62503` | 72192 | `bridge/bin/GWBridge.dll` |
| `3d7a6f5627a2db4a667de5ae73057c4027379b9d0f411b538c76d82e7a9e905c` | 154 | `bridge/bin/SHA256SUMS` |
| `ab28a3001d0b032105ee26b8306aa76da58e212fc43c673559f142bec2b46bbd` | 348878 | `bridge/bin/gwca.dll` |
| `3657cb2be94199cc57d96d867a8279370dff854be2fb1fb37e950b54060209cd` | 1531 | `conf/farm/Default Farm Configuration.json` |
| `957e73133b229bd2ae7a31ea6535d635453f991cec8f700f16f9093a9635765f` | 146508 | `conf/loot/Default Loot Configuration.json` |
| `b7586b24c7bb716e1db1248ebbeef76f034bbb6ee0d28dd442387f3ae11ce19e` | 126273 | `conf/loot/Masterloot.json` |
| `2a66d051c4df8f5557f6bbe36126a76dec7f1df8bbdd3984f4bc3737bea75f21` | 84 | `conf/storage/README.txt` |
| `c0fbda00379c9f5a90bf58a04cc8eb01f0af77339c672734dc719333416f6a92` | 4053 | `doc/BotsHub AutoIt Tips & Tricks.md` |
| `ee204b56ded5719f546c1e4ba79ac58056904e79b0877ce04d41030982f78dd5` | 2156 | `doc/BotsHub AutoIt clean code guidelines.md` |
| `abe8115e63bfa2760ab2735d4740b5b283b0623a3fb14b18ff6eea1a941cf592` | 21352 | `doc/BotsHub original README.md` |
| `c1d069ffe830453f8fe76306801378665a715a0afd1fa7305562f5641b79676a` | 377456 | `doc/Dealing_with_Dll.pdf` |
| `beb42683adfb208b9faeca0cedc21322c0e91a6b0e801b95b12fea1b2b60efe0` | 9235 | `doc/GWA2 Reverse Engineering.md` |
| `b0b19a6d35a1bd9ed2b1903b2a5daad495f864b1e5fb6685da42d674c751dfb3` | 9904 | `doc/dependencies_scanner.ps1` |
| `8947a17ab59ec63b45814828581da5cec169c5f7da7a101f82459e93fd09fbcc` | 3133 | `doc/includes_generator.ps1` |
| `545f965ae1e5fd3d819ad669a6e416c00e073ad14fb0e2f593fa3e679ba11900` | 2068 | `doc/renamer_tool.ps1` |
| `afd440ab2d4bed1f7b5de32b0b6437fb78079e8ef7ebb805259a7a31a7ed72f1` | 5198 | `doc/save.jpg` |
| `db9b0748eb5a1d4d0cc2133c9ee6b8f504a5f1945a9917c22ae7a7803c328fe3` | 8177 | `doc/upgrades_helper.csv` |
| `ef2c33f9eed43b01be9638f33b2f52c8033a89f0ad07aef1cf881ad4346a9d0f` | 14816 | `docs/images/about.png` |
| `3f59c29b03cfcc7cb42f02c58e585566209219f092f83b5e3d47e5ef4fc28e3b` | 7766 | `docs/images/build-info.png` |
| `772b20d8f68d4b58d686711ea9382add650f24ce932d020b6edb188c3bb2b4eb` | 9594 | `docs/images/follower.png` |
| `6509b7957d6092b7d6689ededecab494c6f77c1597a3354166e2ffa8e6df9749` | 11451 | `docs/images/inventory.png` |
| `03e0308a18c8430139d1793a09a6fae25c3ce053d4c45f6b33eb41b579f44fb1` | 14058 | `docs/images/main.png` |
| `b06d3fdff4104df176312f144c8fe57b637bc9ce86a0dbeacc789e83822313b6` | 14143 | `docs/images/setup.png` |
| `84ebf88e67117f8ef39d46df44121665f9993d1f80d589cdbe084e6067e73255` | 18450 | `docs/images/storage-setup.png` |
| `602dc742389a10d738cb573ab4605934752bb4d7e9eb3060efbdb5a08362a560` | 15801 | `docs/images/team.png` |
| `896e68fb42c105be43830b2a165c8af5c738dc19190f3b6f16a73ac12e90ea6d` | 17891 | `docs/images/titles.png` |
| `9c02c8738e20621564f3c83295c6bb3f6a7cd369456dffa930c0ec25e725a5be` | 16062 | `docs/images/tools.png` |
| `44d5ad55fb0b51c8a34dbd42da6b362303ce8a5fbaadf57c288bc6626af898fc` | 2075 | `docs/images/top-right.png` |
| `e5a7737e0387aac8bc602e77f2331859a2666112263aff6390e4768dea6e3afd` | 114952 | `lib/BotsHub-BuildInfo.au3` |
| `2100df3e3327895fcceec81aab38bcb02423550bac79bcc38437d504e8e93f0c` | 2676 | `lib/BotsHub-Constants.au3` |
| `951059626b82d0efafa06425860a3d5436247f9ecdb4b0e00d5e6ac36a7e1889` | 117900 | `lib/BotsHub-GUI.au3` |
| `8022498011e3a1e46f83538adeeb51d3f2ebca08a3cc6c0dadfc1f0bdf581d6c` | 2651 | `lib/BotsHub-Theme-Colors.au3` |
| `356bf91ff689d89d5bebdc5483efa230c1416cc7a1c5f6504e343ce4b1ee8408` | 12700 | `lib/BotsHub-Theme.au3` |
| `f4884aa717f0ef6a70dbc23fe3a78e1940ed329a8cf0f38d58088963bbca7f7b` | 16372 | `lib/Build_PW_Heroic-Refrain.au3` |
| `cf60d00de6988c32c569e9d7ef412acb6d02361273620f776271e96053a72db4` | 110528 | `lib/GWA2.au3` |
| `29269bd61de95a5f01f506ed2e6b757e146a9327ad2f7226bc4404638ac20d58` | 148565 | `lib/GWA2_Assembly.au3` |
| `e40f4d4e610af6a97b85f8e8f3d162d5ce8a55361ae84591048391a3f389db16` | 13263 | `lib/GWA2_Assembly_Chatlog.au3` |
| `810fab5415cfb19b824f7730656ff41258c337a3e43541c14afe4a271323c21e` | 11008 | `lib/GWA2_Headers.au3` |
| `476a44bec13f3ee5a4b4c1e5015876f6c3d87a8ed288d25c99e8fa4f7cefde5f` | 24392 | `lib/GWA2_ID.au3` |
| `5e98908e3079b92bcf690250e2de2304414eff665e84cf49947682dd222d30c4` | 118252 | `lib/GWA2_ID_Items.au3` |
| `5f3c64f80b9afcea8697941c7881a0a02cde0c0b957dce8bac60a28acd6383eb` | 92168 | `lib/GWA2_ID_Maps.au3` |
| `25c6bf610d36b3af63cd3152d98c02531c17e96f3714aa7d937d798c491d2854` | 166334 | `lib/GWA2_ID_Quests.au3` |
| `3422522ed7c6b75133c5255ec5a64e0ddb31ba1f2d555ec91cdda3958ad3ef53` | 138146 | `lib/GWA2_ID_Skills.au3` |
| `641e07879bea60eabce859c4f69d4e59dd514803befb53867d6947e2dffed1c3` | 33609 | `lib/JSON.au3` |
| `f39b16e41ac1642804bfda10e82bc5cca5c14ffb5e3cadfc1675689569d8678e` | 58095 | `lib/SQLite.au3` |
| `b03842e7b7797e345cebfdd4b189d4759b3c8b6036b99f9a80fad59d3d13cacc` | 289 | `lib/SQLite.dll.au3` |
| `509f796b049eaa4f9ab4b6334d3bd30c99f59c36fe931b7356901ecafb8d5fd8` | 36678 | `lib/Utils-Agents.au3` |
| `44e990153b2b565d51765b3edc6e2429b483a876fe4c9aa3d2b7c31728c2069b` | 5880 | `lib/Utils-Console.au3` |
| `2787fd02bccecdd978318f2535e52887326ac308a06e2dcd185efa53f314b2c7` | 15540 | `lib/Utils-Debugger.au3` |
| `a00152e0b6afefc5c461c5d42b4fa69524f2a1c0fef8b3c83699bcf86ce121d7` | 33001 | `lib/Utils-ItemsPanel.au3` |
| `e703981f5a2bd74a05431c81b7bb695da90cc4bf5dc6ce985dcc444ecbf8e3fe` | 170635 | `lib/Utils-Items_Modstructs.au3` |
| `4a242de6ffdcc55ff99d403ecfbadc860249cef267e296f3621fd636277167a3` | 7893 | `lib/Utils-Session.au3` |
| `2c604cb154398955dbdc965cb8be1af2db3d42b4e9b9394c300cfb44f0ea11e4` | 12435 | `lib/Utils-ShadowForm.au3` |
| `7e188cb83c8d43393ad5a3e2ff3a8315a03439994f5daae385d5bed7ad42172e` | 14080 | `lib/Utils-Shared_Memory.au3` |
| `024ce287e58abd54443efcce334b0a98f2e45e878c221ea2e7a23e4dd989619b` | 196511 | `lib/Utils-Storage.au3` |
| `06da3266c27e65e3b3a85ac27cda1d805828b8ee63b27a99229200445e6904f2` | 24863 | `lib/Utils-StorageSetup-GUI.au3` |
| `e6e6b5dfc43f03f134a1bf36d195d93797a833b84753b41de36b5c20843d0771` | 77216 | `lib/Utils-StorageSort.au3` |
| `11009c31589cf97ad0e40413d451a8c6c587869cb6a4c69d04543b7df514fd05` | 13111 | `lib/Utils-StuckWatchdog.au3` |
| `abb45fd1f4996e7378b6316b9f1d09e6a0794f5aa38c055605debcf040fd6206` | 34906 | `lib/Utils-TitlesTab.au3` |
| `08ba856f4fa2daf79d57b1438336173c9f4bc7f93e319fa310a7763e68a6944f` | 115497 | `lib/Utils.au3` |
| `9dfb9dcc1378446acda8b33035f8a145dcfbc15871c0063417f79a0719a6a0e8` | 2539008 | `sqlite3.dll` |
| `784866bebd1f8184c5141550b6db0d5d6b8c75965c256e2fb0bef02cfa723a3b` | 7050 | `src/LoadWaitHelpers.au3` |
| `3282c99ceb9ad260b3394bc632c658b87c279e1ebe67dbda8217833edff982ff` | 7700 | `src/farms/CoF.au3` |
| `08599a65386584fab7aa56a15cb7ff19c68afa7a6fb2db3f0c837ef2160f76c3` | 10296 | `src/farms/Corsairs.au3` |
| `837e09726de92744b83a3fee1d0db8c8cf436fd5dac016249611fb93f9435f4c` | 8566 | `src/farms/DragonMoss.au3` |
| `fd84339b9b9fdb0f211ac76ab4848f09e5ad8793d0f2494bfb24b46ec6a3f63d` | 9972 | `src/farms/DrakeFlesh.au3` |
| `76d788e7cf32c0b5e0227ac59ee941a117e690ee8d389ce6228a38a1eb93b915` | 3859 | `src/farms/EdenIris.au3` |
| `72913704e12eb7e3bcaf57acc01d55ceff12e125f80c1d40b175a2d2c58f3a2e` | 11495 | `src/farms/Feathers.au3` |
| `f53d2dbd1e384e18492225f2f218571a808083cde8eff230c2b67fb1411131e1` | 12326 | `src/farms/FoWTowerOfCourage.au3` |
| `7824626bed65cb72d4551a56f36a23348cddf3ce2dd76870c408914f77e1a402` | 23563 | `src/farms/GemstoneMargonite.au3` |
| `8ec67b44d5ca07f3dcd33661d52ca768a559940d5a2eb08d1ba47797f3320b0e` | 14504 | `src/farms/GemstoneStygian.au3` |
| `f65101ec52108112ccfa1a6ca378306d60007a79bef89e22a1c260b9e8fb00cb` | 9625 | `src/farms/GemstoneTorment.au3` |
| `ab9ea25e011592302ea9f11ac07fecb7348705ef74365f87b486c3b5161717a8` | 8929 | `src/farms/Gemstones.au3` |
| `f13993c3110fb530af8cb1ce2c9033fa5e7029fcb775de4b9cf5632eed4bf063` | 10297 | `src/farms/JadeBrotherhood.au3` |
| `a2ee83879d816adc35a4a75a6de0f4314669f125d09a294f29ae1911d64903d9` | 10338 | `src/farms/Kournans.au3` |
| `62dc8e50d07912d732d1aad99f82df2afb1ffb211709200a6638920e01a8f750` | 9776 | `src/farms/Lightbringer-Sunspear.au3` |
| `7bed9d225377380fc2ea9005a9bf50473f697c2263f64f9b6a9acc392af72bec` | 4154 | `src/farms/Lightbringer.au3` |
| `03a2b3eb793f1ddcd7bd1ccf41afd9a4c59388a81612c2c2f8da9d46256d7d75` | 7979 | `src/farms/Mantids.au3` |
| `476f68af94014dc1a856cac6e6223b0a2fbae27a173b8d449e7fc0078f1ff970` | 3963 | `src/farms/Minotaurs.au3` |
| `d0395496a771c0dc420b19c527cffb42876a28f175cb0d2bc66cf52e3f7aa004` | 13920 | `src/farms/Raptors.au3` |
| `3ea6f25651dec367349dabd9e0bda726cd13905374970a64dd5d7f6a93dd6a8f` | 9144 | `src/farms/SkaleFins.au3` |
| `08c0649cf5a43e4f87564aee0a9252ed8fe88c520faee5d772a81bd9fa64fff7` | 11046 | `src/farms/Skrees.au3` |
| `984c864d71f5968fb1dc83a421cd1fbc6de7378cf14cab5b511ded6680d62569` | 13814 | `src/farms/SpiritSlaves.au3` |
| `8cfb77e712c74cfbc79e9246dda5ee9294b2108ced959ba78b5a7c811a40ae9f` | 24491 | `src/farms/Vaettirs.au3` |
| `7ac77934f4cd39560d3c89c3b03ff1ccb0c8950f382957ffa80c050388604c3b` | 14384 | `src/farms/Zodiac.au3` |
| `3f796a7fe3fbd28c46a8d40de6ac086c2ed1a4b1b6152b812e90131c86a2d59c` | 6314 | `src/missions/Deldrimor.au3` |
| `28e9673d1fad45d52f589f4eb1efec2e22d9efcf7013a7840d3dddd1a3e325ba` | 22931 | `src/missions/FoW.au3` |
| `3da152caaa92fba2a99910d3ab378562cbdae343d55d0123e612f1cf04ace938` | 15042 | `src/missions/Froggy.au3` |
| `a4348a8405c32c3143f00d787f4a886d3e3c389390d08f6cbaff5e99b503d904` | 9738 | `src/missions/GlintChallenge.au3` |
| `61218290ed30a8310feddd83ac6a8451e6f88450f745e5cf21e807ae69a5cdc8` | 14079 | `src/missions/Kilroy.au3` |
| `7f314f6ea40f1291d6c7e0f1cfaf8e4300a8851f77642aa76c82ce9f2ef3269a` | 24831 | `src/missions/MinisterialCommendations.au3` |
| `de7d021f0520ce934d3cea3d45ed1fd4c462bde23cc57aafde53ddd8a522e5ba` | 4372 | `src/missions/NexusChallenge.au3` |
| `a8c76399460267b5a831099ac55347f91ed2c57960d922b682517caebb84e0a9` | 22808 | `src/missions/SoO.au3` |
| `e565edb58620ccfff260bf3bb1cbba5752232b4dfa16365b562130700f8dd0de` | 5120 | `src/missions/SunspearArmor.au3` |
| `9847de99595bcec917e2aebdf66cb8348d265b51bcc2c6de96b007d1090d25f6` | 13524 | `src/missions/TunnelsOfTheForsaken.au3` |
| `842db78afe4ba08c150f1754b0caf1ccf17ff9525741aca3f83e122def5ee733` | 59341 | `src/missions/Underworld.au3` |
| `4b0dabceca4c45807f52a691d9777e1aa343a2c54631bf0fe08cd9ee5495d530` | 6341 | `src/missions/Voltaic.au3` |
| `33d1b58ddab743a55ece4fca5be89d71a8b8d993c29b46c7b5f9ba2b258b18fa` | 17788 | `src/missions/WarSupplyKeiran.au3` |
| `bc22ac30216fdc96460ba3524699745a279b2b96edc1034821a85747435f9bb6` | 11975 | `src/runs/Boreal.au3` |
| `af49ff5c419dac575087fa678cc6ca6fbc11b2172bee778607f160dfe3423d89` | 16252 | `src/runs/ChestFarmCommon.au3` |
| `e76a4d99a782b6d058630149ac10025b0afaf0d3780d0c0c968a17c0c1e33ed2` | 15774 | `src/runs/MagmasRun.au3` |
| `24e44d2bd0b2ac7ee93ffe51940e430f40714084a77ed461b3fc8c41391c5a7f` | 8612 | `src/runs/Pongmei.au3` |
| `3558b9b57e3f2179af5456cc3440272f2e05998848c180bf99a6f9f12af88f9f` | 15174 | `src/runs/Tasca.au3` |
| `1e955c923e1a1f4783fe199334a97c276f687daca03baa321c9ed0fe688d56ca` | 15641 | `src/titles/LDOA.au3` |
| `30048b380e7d99b2a8db046c11900402a3c282e81f2503447309c1b7d3a91ec2` | 3322 | `src/utilities/BonderFollower.au3` |
| `0a4fdb19312783c52cbb70296114688f67a54257fd2f5276374b857af3625c4d` | 1345 | `src/utilities/BonderModes.au3` |
| `c32e39b7a51be0205c8e351146b1b1ce4d65d15bc2e6c5ff43a748f25a662ac4` | 33351 | `src/utilities/EctoToGold.au3` |
| `c3600c8efe6fc5dbd625f207b23ad91d3d13c906cb425aa19e5c61a6d5cec166` | 13537 | `src/utilities/Follower.au3` |
| `444c1cce6f40ef99650d8582c411e57db841ffdc894382435b523bc9620c9a1e` | 10172 | `src/utilities/OmniFarmer.au3` |
| `3e2522541dc2bf5039cb10223e6ff502c0994ee3044a3aee88ab5c359d7f2fac` | 10138 | `src/utilities/TestSuite.au3` |
| `239c6ced41eccec475d8295981adf5fd1570367c92e9ba28d70d8c5b70742b0e` | 8349 | `src/vanquishes/Asuran.au3` |
| `b7bb0ea8b81bc96bdaaaf09cd93c13f2de343a9954778408ea84f0fabfcd450c` | 6853 | `src/vanquishes/KurzickDrazach.au3` |
| `3b2dc33b57b10e0a670d7077ca68893824f8fc2627a5aa1146027446bf0c3b05` | 11870 | `src/vanquishes/KurzickFerndale.au3` |
| `6a3efe36f8d50735f49111c090b27dbd38dbe0df0d11df215f68938df6ebf5bd` | 6292 | `src/vanquishes/LuxonMountQinkai.au3` |
| `ad3246b70bc1ec63d5ab0c8a3c7bff6fa16eb0ab6f8b31a638fab0e68e99f23b` | 6890 | `src/vanquishes/LuxonSilentSurf.au3` |
| `1dfedb3b219cc0a913097ba8c163f131d136dd24023f6958314c0108844db839` | 9318 | `src/vanquishes/Norn.au3` |
| `209a034841f6538b530e70c92dc6f2accee64586ac473d4977bb69be08b9daec` | 8776 | `src/vanquishes/Vanguard.au3` |

135 files (this file excluded).
