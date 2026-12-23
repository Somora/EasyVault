# Embedded libraries

Replaced the local API-incompatible imitations with unmodified upstream sources on 2026-10-23.
Keep upstream library names, revision numbers, callback APIs, and storage layouts intact.

| Library | Embedded revision | Source |
| --- | --- | --- |
| LibStub | 2 | [Ace3](https://github.com/WoWUIDev/Ace3/blob/5a9344990ef9b437012e9d9e8531c3c6f88f4f8e/LibStub/LibStub.lua) |
| CallbackHandler-1.0 | 8 | [Ace3](https://github.com/WoWUIDev/Ace3/blob/5a9344990ef9b437012e9d9e8531c3c6f88f4f8e/CallbackHandler-1.0/CallbackHandler-1.0.lua) |
| LibDataBroker-1.1 | 4 | [tekkub/libdatabroker-1-1](https://github.com/tekkub/libdatabroker-1-1/blob/1a63ede0248c11aa1ee415187c1f9c9489ce3e02/LibDataBroker-1.1.lua) |
| LibDBIcon-1.0 | 57 | [WoWAce upstream](https://repos.wowace.com/wow/libdbicon-1-0/trunk/LibDBIcon-1.0/LibDBIcon-1.0.lua), repository revision 168 |

LibStub declares itself public domain in its source. CallbackHandler's Ace3 license
is included in `CallbackHandler-1.0/LICENSE.txt` (already present in EasyVault's source).

LibDataBroker credits Tekkub. The author's [official project guidance for addon authors](https://www.wowace.com/projects/libdatabroker-1-1)
expressly describes hard-embedding LDB within an addon and declaring the
`libdatabroker-1-1` tools-used relationship. The [project license](https://www.curseforge.com/wow/addons/libdatabroker-1-1/license)
otherwise reserves rights; the unmodified library is included only within the addon,
not redistributed separately or relicensed.

LibDBIcon credits Funkeh, Rabbit, and copystring; although the upstream TOC has an
older generic rights-reserved label, the [official project license](https://www.curseforge.com/wow/addons/libdbicon-1-0/license)
for the current release is Ace3 Style BSD, which permits embedding subject to retaining
its copyright notice, terms and disclaimer. The matching license text is included
in `LibDBIcon-1.0/LICENSE.txt`. The [author's project description](https://www.wowace.com/projects/libdbicon-1-0/)
also explicitly describes inclusion within other addons. Do not redistribute
these libraries as standalone projects or remove the notices.

These third-party libraries retain their own terms and are not relicensed by the
addon's root GPL license.
