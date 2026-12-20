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

## Mandatory continuation policy (V2)

આ policy દરેક AI developer session અને દરેક CI continuationમાં લાગુ પડે છે:

1. **Never stop at the first blocker.** કોઈ એક command, secret, workflow, permission, build અથવા device check નિષ્ફળ જાય તો ફક્ત સંબંધિત taskને `❌ Failed` અથવા `⏳ Pending` તરીકે નોંધો. બાકીની independent tasksની queue તરત ચલાવો.
2. **Drain the unblocked queue.** દરેક sessionમાં બધી સલામત અને ઉપલબ્ધ tasksનું કામ કરો: source audit, scene/script validation, automated tests, performance/static checks, documentation, workflow inspection, artifact metadata અને release-readiness review. એક task પછી આગળના unblocked task પર જાઓ.
3. **Use evidence, not assumptions.** દરેક task માટે expected result, command/workflow, actual output, commit SHA અને run/artifact ID નોંધો. કોઈ output ન મળે તો સફળતા ન માનો.
4. **Recover intelligently.** Failure થાય ત્યારે પહેલાં exact step/log વાંચો, root cause ઓળખો, smallest safe fix કરો અને સંબંધિત test ફરી ચલાવો. Transient failures માટે વધુમાં વધુ બે retries; deterministic failures માટે એક કારણ-આધારિત fix પછી retest. Same unchanged retry loop ન ચલાવો.
5. **Isolate human-only gates.** OTP, account authorization, original keystore correction, legal declarations, Play Console approval અને physical phone interaction માત્ર માલિક કરી શકે. એ gateને એક વખત ચોક્કસ, non-secret action સાથે નોંધો; તે દરમિયાન source, QA automation અને અન્ય release-preparation tasks ચાલુ રાખો. Owner response ન હોય તો એ જ વિનંતી ફરીથી ન મોકલો.
6. **Protect existing work.** પહેલાં repository state અને branch head ચકાસો. Existing files/features overwrite, reset, force-push, signing-key rotation અથવા broad refactor ન કરો. Minimal diff અને expected SHA/branch checks વાપરો.
7. **Prevent false completion.** Build queued/running હોય તો `🔍 Needs Testing`; build failed હોય તો `❌ Failed`; owner/device/legal gate બાકી હોય તો `⏳ Pending`. Debug APKને Release APK ન કહો. Automated smoke testને physical gameplay test ન કહો.
8. **Close the loop.** દરેક meaningful change પછી test ચલાવો, commit કરો, CI run પૂર્ણ થાય ત્યાં સુધી status poll કરો, failed jobsના logs તપાસો, artifactsની હાજરી/size/checksum/metadata verify કરો અને `DEVELOPMENT_STATUS.md` અપડેટ કરો. Workflow હજુ ચાલે તો પરિણામ pending તરીકે જ રાખો.
9. **No fake autonomy.** ChatGPT session બંધ થયા પછી સતત backgroundમાં કામ કરી શકવાની ખાતરી ન આપો. Repositoryમાં scheduled/CI automation હોય તો તેની વાસ્તવિક trigger અને resultથી જ દાવો કરો. નવી paid service અથવા external agent માટે માલિકની મંજૂરી જરૂરી છે.
10. **Session exit condition.** ફક્ત ત્યારે જ session પૂર્ણ ગણો જ્યારે બધા હાલના unblocked tasks execute થઈ ગયા હોય અને બાકી દરેક task માટે સ્પષ્ટ blocker/owner gate અથવા actual CI completionની રાહ નોંધાયેલી હોય. “એક error આવ્યું એટલે કામ બંધ” માન્ય નથી.

### Priority order when a task is blocked

`P0 Security/data integrity -> P1 Existing source/build breakages -> P2 Gameplay correctness -> P3 Android export/release validation -> P4 Performance/accessibility polish -> P5 Store preparation/documentation`.

P0/P1 issue હોય તો તેને પહેલા સંભાળો; અન્ય independent tasks parallelમાં ચાલુ રાખો. Secret values ક્યારેય fetch/log/print ન કરો અને signing validation ક્યારેય skip ન કરો.

### Required session summary

દરેક resume પર ટૂંકમાં નોંધો: latest main SHA, status file revision, current workflow run IDs/status, last verified artifact, active blocker(s), next unblocked tasks. આ summary માત્ર repository evidence પરથી બનાવો.
