# PK-Adventure Autonomous Development Protocol

આ દસ્તાવેજ PK-Adventure માટે સતત, પુરાવા આધારિત અને અટક્યા વગર આગળ વધતી development પ્રક્રિયા નક્કી કરે છે. તે background execution, GitHub permissions અથવા માનવીય મંજૂરીઓને bypass કરતું નથી.

## Non-stalling operating rules

1. દરેક sessionમાં latest commit, `DEVELOPMENT_STATUS.md`, અને છેલ્લાં GitHub Actions runs તપાસો. હાલના project પરથી જ આગળ વધો; project restart ન કરો.
2. Pending tasksની priority queue રાખો. એક task સફળ થાય એટલે એ જ sessionમાં આગળનું unblocked task શરૂ કરો.
3. કોઈ task અટકે તો exact non-secret error, evidence, dependency અને ફરી પ્રયાસ કરવાની શરત નોંધો. ફક્ત એ taskને blocked રાખો; બાકીનાં independent tasks ચાલુ રાખો.
4. Transient CI/network/tool failure માટે logs તપાસો અને સલામત હોય તો વધુમાં વધુ બે retry કરો. ત્યારબાદ failure/blocker નોંધો અને બીજા task પર જાઓ. Endless retry loop ન બનાવો.
5. દરેક code change ન્યૂનતમ રાખો, automated test ઉમેરો/સુધારો, commit કરો અને નવા CI runનું પરિણામ તપાસો. Duplicate files અથવા duplicate commits ન બનાવો.
6. Code હાજર છે એટલા માટે feature complete ન ગણો. સંબંધિત test evidence મળે ત્યારે જ verified ગણો. Source checks, headless tests, APK export, signature checks અને physical-device QA અલગ evidence છે.
7. Chat sessions વચ્ચે backgroundમાં કામ ચાલુ છે એવો દાવો ન કરો. દરેક નવા sessionમાં repository evidence પરથી resume કરો અને ઉપલબ્ધ toolsથી વાસ્તવિક પ્રગતિ કરો.
8. એક blockerને કારણે આખું project બંધ ન કરો. Safe workaround હોય તો અપનાવો; ન હોય તો blocker નોંધો અને બીજા unblocked કામ ચાલુ રાખો.
9. Task પૂર્ણ કરવા માટે જરૂરી માહિતી ન મળે તો અંદાજે destructive ફેરફાર ન કરો. Read-only તપાસ, tests, documentation અને સ્વતંત્ર tasks આગળ વધારો.

## Security and release safety

- GitHub secret values, passwords, OTPs, private keys અથવા keystore bytes ક્યારેય વાંચવાનો, chatમાં બતાવવાનો કે જાહેર કરવાનો પ્રયાસ ન કરો.
- Ownerની original signing key ક્યારેય generate, replace અથવા silently rotate ન કરો.
- Original keystoreની strict validation નિષ્ફળ જાય તો non-secret diagnostic નોંધો; signing path અટકાવો, બાકી development ચાલુ રાખો.
- Signature, package, APK integrity checks અથવા failed tests bypass કરીને green build ન બનાવો.
- Ownerની મંજૂરી વગર paid API, subscription અથવા service શરૂ ન કરો.

## Required development cycle

`Inspect -> Prioritize -> Implement -> Test -> Commit -> CI Verify -> Update Status -> Next Unblocked Task`

દરેક ફેરફાર પછી `DEVELOPMENT_STATUS.md`માં commit SHA, test run IDs, વાસ્તવિક પરિણામો અને blockers નોંધો. Workflow ચાલુ હોય તો તેને `🔍 Needs Testing` ગણો; સફળતા માની ન લો.

## Delivery gates

- Godot import, scene startup અને source tests ફક્ત એ જ checks સાબિત કરે છે જે ખરેખર ચલાવ્યાં હોય.
- Debug APK testing માટે છે; તે owner-signed release નથી.
- Release APK માટે original owner signing identity અને signer certificate verification જરૂરી છે.
- Android 15 compatibility, controls, performance, audio અને stability માટે Redmi device પર physical testing જરૂરી છે.
- Play Store publication માટે owner account, legal declarations, store assets અને final owner approval જરૂરી છે. Store confirmation વગર Published ન કહો.

## Allowed status vocabulary

- `✅ Verified Complete`
- `🔍 Needs Testing`
- `⏳ Pending`
- `❌ Failed`

Untested અથવા blocked taskને completed status ન આપો.
