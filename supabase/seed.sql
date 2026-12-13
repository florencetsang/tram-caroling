-- Seed data for the Tram Caroling MVP. IDs match src/data/demo.ts.
-- Safe to re-run: existing rows are updated in place.

insert into public.events (id, name, starts_at) values
  ('00000000-0000-0000-0000-000000000001', 'HOLY NIGHT, CITY LIGHTS • DEC 13', '2026-12-19 19:00:00+08')
on conflict (id) do update set name = excluded.name, starts_at = excluded.starts_at;

-- Route: Whitty Street Tram Depot -> Causeway Bay -> Happy Valley loop -> back to Whitty Street.
insert into public.districts (id, event_id, name, name_zh, story_title, description, source_label, source_url, sort_order, start_lat, start_lng) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000001', 'Shek Tong Tsui', '石塘咀', 'Someone to turn to', 'A meal, a place to wash and dependable company all matter to everyday life. On Fung Mat Road, Saint Barnabas’ Society and Home offers practical support and outreach. Nearby elderly services also help people manage daily life at home. Both are reminders of the difference steady, personal care can make.', 'Saint Barnabas'' Society and Home', 'https://sbsh.org.hk/en/our-service/', 1, 22.2866, 114.1365),
  ('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-000000000001', 'Sai Ying Pun', '西營盤', 'Room for everyday life', 'Homework, dinner, laundry: ordinary parts of an evening, each needing space. Sai Ying Pun’s community living room offers shared kitchen, study and laundry facilities for eligible subdivided-flat households across Central and Western District. These shared spaces can ease daily routines and give neighbours opportunities to know one another.', 'swd.gov.hk', 'https://www.swd.gov.hk/storage/asset/section/575/tc/CLR/CLR_Programme_Brief_c_SYP_202602.pdf', 2, 22.2866, 114.142),
  ('00000000-0000-0000-0001-000000000003', '00000000-0000-0000-0000-000000000001', 'Sheung Wan', '上環', 'The people behind a familiar shop', 'A familiar shop carries years of skill, regular customers and relationships built over time. Major repairs at Western Market began in November 2025, following plans to relocate its fabric traders. Changes to a place also shape the working lives connected to it, including decisions about continuing a business or moving on.', 'URA', 'https://www.ura.org.hk/en/project/heritage-preservation-and-revitalisation/western-market', 3, 22.2872, 114.147),
  ('00000000-0000-0000-0001-000000000004', '00000000-0000-0000-0000-000000000001', 'Central', '中環', 'The lives behind the work', 'Central’s working life includes boardrooms, shop counters and the households supported by domestic workers. At St John’s Cathedral, Sunday advice grew into HELP for Domestic Workers. That local history points towards a shared concern across different kinds of work: being treated fairly, acting with integrity and having room for life beyond the job.', 'HELP for Domestic Workers', 'https://helpfordomesticworkers.org/about-help-for-domestic-workers/', 4, 22.284, 114.1565),
  ('00000000-0000-0000-0001-000000000005', '00000000-0000-0000-0000-000000000001', 'Admiralty', '金鐘', 'Decisions that reach into daily life', 'At the High Court on Queensway, a resource centre helps people without lawyers understand forms and procedures in specified civil cases. Nearby, Tamar is home to government offices. Across both settings, people depend on decisions being made with integrity and on information being communicated clearly and patiently.', 'RC Service', 'https://rcul.judiciary.hk/rc/eng/servicePro.jsp', 5, 22.2795, 114.163),
  ('00000000-0000-0000-0001-000000000006', '00000000-0000-0000-0000-000000000001', 'Wan Chai', '灣仔', 'Help within reach', 'Finding help can involve knowing whom to ask, having time to get there and understanding the information provided. Wan Chai’s community services include support for carers and assistance for ethnic-minority neighbours. A useful referral, a clear explanation or help arranging care can make the next step easier.', 'had.gov.hk', 'https://www.had.gov.hk/rru/tc_chi/programmes/support_service_centres.htm', 6, 22.2772, 114.169),
  ('00000000-0000-0000-0001-000000000007', '00000000-0000-0000-0000-000000000001', 'Causeway Bay', '銅鑼灣', 'Everyday life behind the busy streets', 'Behind Causeway Bay’s familiar shopping streets are homes, schools and places of care. At 66 Leighton Road, Po Leung Kuk provides residential care for children. Their everyday needs include what helps any child grow: security, dependable adults, friendship and room to play.', '社會福利署', 'https://www.swd.gov.hk/tc/pubsvc/district/ewc/infobook1/', 7, 22.2794, 114.1804),
  ('00000000-0000-0000-0001-000000000008', '00000000-0000-0000-0000-000000000001', 'Happy Valley', '跑馬地', 'People to stand beside', 'Hong Kong Sanatorium & Hospital on Village Road gives us a local reason to remember people facing illness and those caring for them. Waiting for answers, receiving treatment or supporting someone through a difficult period can involve practical needs as well as emotional ones. Steady companionship matters alongside professional care.', 'HKSH', 'https://www.hksh.com/location/happy-valley', 8, 22.2775, 114.1818)
on conflict (id) do update set
  name = excluded.name, name_zh = excluded.name_zh, story_title = excluded.story_title, description = excluded.description,
  source_label = excluded.source_label, source_url = excluded.source_url,
  sort_order = excluded.sort_order, start_lat = excluded.start_lat, start_lng = excluded.start_lng;

-- Remove districts dropped from the route.
delete from public.prayer_items where district_id in (
  select id from public.districts where event_id = '00000000-0000-0000-0000-000000000001' and sort_order > 8
);
delete from public.districts where event_id = '00000000-0000-0000-0000-000000000001' and sort_order > 8;

-- Remove prayer items dropped from the route.
delete from public.prayer_items where district_id in (
  select id from public.districts where event_id = '00000000-0000-0000-0000-000000000001'
) and id not in (
  '00000000-0000-0000-0002-000000000011',
  '00000000-0000-0000-0002-000000000012',
  '00000000-0000-0000-0002-000000000021',
  '00000000-0000-0000-0002-000000000022',
  '00000000-0000-0000-0002-000000000031',
  '00000000-0000-0000-0002-000000000032',
  '00000000-0000-0000-0002-000000000041',
  '00000000-0000-0000-0002-000000000042',
  '00000000-0000-0000-0002-000000000051',
  '00000000-0000-0000-0002-000000000052',
  '00000000-0000-0000-0002-000000000061',
  '00000000-0000-0000-0002-000000000062',
  '00000000-0000-0000-0002-000000000071',
  '00000000-0000-0000-0002-000000000072',
  '00000000-0000-0000-0002-000000000081',
  '00000000-0000-0000-0002-000000000082'
);

insert into public.prayer_items (id, district_id, title, body, sort_order) values
  ('00000000-0000-0000-0002-000000000011', '00000000-0000-0000-0001-000000000001', 'People without a secure home', 'For people sleeping rough or in insecure accommodation: somewhere safe to stay, support they can trust and practical help towards greater stability.', 1),
  ('00000000-0000-0000-0002-000000000012', '00000000-0000-0000-0001-000000000001', 'Older neighbours', 'For older neighbours who live alone or would welcome extra support: dependable company, help with daily needs and friendships across generations.', 2),
  ('00000000-0000-0000-0002-000000000021', '00000000-0000-0000-0001-000000000002', 'Families in limited space', 'For safer, more adequate homes, manageable living costs and patience within households. For shared spaces where families can find friendship and support.', 1),
  ('00000000-0000-0000-0002-000000000022', '00000000-0000-0000-0001-000000000002', 'Children growing up here', 'For room to learn, play and rest; encouraging adults; and opportunities to discover their interests and develop their abilities.', 2),
  ('00000000-0000-0000-0002-000000000031', '00000000-0000-0000-0001-000000000003', 'Shopkeepers and their teams', 'For viable livelihoods, fair arrangements and wise decisions through change. Remember staff and families whose income depends on these businesses.', 1),
  ('00000000-0000-0000-0002-000000000032', '00000000-0000-0000-0001-000000000003', 'People carrying skills forward', 'Give thanks for knowledge and trust built over years. For opportunities to pass on specialist skills and for people learning a trade.', 2),
  ('00000000-0000-0000-0002-000000000041', '00000000-0000-0000-0001-000000000004', 'Domestic workers', 'For fair pay, privacy, proper rest and safe working relationships. For friendship, connection with family and trustworthy help when difficulties arise.', 1),
  ('00000000-0000-0000-0002-000000000042', '00000000-0000-0000-0001-000000000004', 'Business leaders and their teams', 'For honest decisions, fair treatment of colleagues and customers, and courage to act responsibly. For meaningful work and time for relationships and rest.', 2),
  ('00000000-0000-0000-0002-000000000051', '00000000-0000-0000-0001-000000000005', 'People relying on the courts', 'For clear information, access to appropriate legal advice and a fair hearing, particularly for people navigating proceedings without representation.', 1),
  ('00000000-0000-0000-0002-000000000052', '00000000-0000-0000-0001-000000000005', 'Those serving the public', 'For wisdom in decisions about housing, services and public resources. For careful listening, impartial service and attention to people who are easily overlooked.', 2),
  ('00000000-0000-0000-0002-000000000061', '00000000-0000-0000-0001-000000000006', 'Family carers', 'For suitable care arrangements, clear information and practical help, so a break or personal appointment becomes possible. For others willing to share responsibility.', 1),
  ('00000000-0000-0000-0002-000000000062', '00000000-0000-0000-0001-000000000006', 'Neighbours facing language barriers', 'For understandable information, appropriate language support and fair access to services. For friendships and opportunities to contribute fully to community life.', 2),
  ('00000000-0000-0000-0002-000000000071', '00000000-0000-0000-0001-000000000007', 'Children receiving care', 'For safety, lasting relationships and wise plans for their future. For learning, friendships and everyday joys, and strength for the adults caring for them.', 1),
  ('00000000-0000-0000-0002-000000000072', '00000000-0000-0000-0001-000000000007', 'Shop and restaurant teams', 'For fair working arrangements, considerate customers, safe journeys home and time to rest. Give thanks for the people whose work makes an evening out possible.', 2),
  ('00000000-0000-0000-0002-000000000081', '00000000-0000-0000-0001-000000000008', 'Patients and those beside them', 'For compassionate treatment, wise decisions and strength for patients, families and healthcare teams. For people to have someone dependable alongside them.', 1),
  ('00000000-0000-0000-0002-000000000082', '00000000-0000-0000-0001-000000000008', 'People affected by gambling', 'For people across Hong Kong facing gambling-related harm: trustworthy help and support towards recovery. For affected families: financial safety, appropriate advice and care of their own.', 2)
on conflict (id) do update set district_id = excluded.district_id, title = excluded.title, body = excluded.body, sort_order = excluded.sort_order;

-- Remove songs dropped from the set list.
delete from public.songs where event_id = '00000000-0000-0000-0000-000000000001' and id not in (
  select ('00000000-0000-0000-0003-' || lpad(n::text, 12, '0'))::uuid from generate_series(1, 11) n
);

insert into public.songs (id, event_id, title, author, song_key, sort_order, session, chordpro) values
(
  '00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0000-000000000001',
  'Hark! The Herald Angels Sing', 'Charles Wesley / Felix Mendelssohn', 'G', 1, '🎄 01 · Christmas Joy',
$cp${title: Hark! The Herald Angels Sing}
{subtitle: Charles Wesley / Felix Mendelssohn}
{key: G}

{start_of_verse: Verse 1}
[G]Hark! the herald [D]angels [G]sing,
"Glory [C]to the [D7]newborn [G]King;
Peace on earth, and [D]mercy [G]mild,
God and [Am]sinners [D]recon[G]ciled!"
[G]Joyful, all ye [C]nations, [D7]rise,
[G]Join the triumph [C]of the [D7]skies;
[C]With th'angelic [Em]host pro[Am]claim,
"[D]Christ is born in [G]Bethle[D]hem!"
{end_of_verse}

{start_of_chorus: Refrain}
[C]Hark! the [Em]herald [Am]angels [D]sing,
"[G]Glory [C]to the [D7]newborn [G]King!"
{end_of_chorus}
$cp$
),
(
  '00000000-0000-0000-0003-000000000003', '00000000-0000-0000-0000-000000000001',
  'Angels We Have Heard on High', 'Traditional French carol, tr. James Chadwick', 'F', 3, '🎄 01 · Christmas Joy',
$cp${title: Angels We Have Heard on High}
{subtitle: Traditional French carol, tr. James Chadwick}
{key: F}

{start_of_verse: Verse 1}
[F]Angels we have [C]heard on [F]high,
Sweetly [C]singing [F]o'er the [C]plains,
[F]And the mountains [C]in re[F]ply
Echo[C]ing their [F]joyous [C]strains.
{end_of_verse}

{start_of_chorus: Chorus}
[F]Glo[Dm]-[Gm]-[C]-[F]-[Dm]-[Gm]-[C]-ria,
[F]In ex[C]celsis [F]De[C]o!
[F]Glo[Dm]-[Gm]-[C]-[F]-[Dm]-[Gm]-[C]-ria,
[F]In ex[C]celsis [F]De[C]-[F]o!
{end_of_chorus}

{start_of_verse: Verse 2}
[F]Shepherds, why this [C]jubi[F]lee?
Why your [C]joyous [F]strains pro[C]long?
[F]What the gladsome [C]tidings [F]be
Which in[C]spire your [F]heavenly [C]song?
{end_of_verse}

{start_of_verse: Verse 3}
[F]Come to Bethle[C]hem and [F]see
Him whose [C]birth the [F]angels [C]sing;
[F]Come, adore on [C]bended [F]knee
Christ the [C]Lord, the [F]newborn [C]King.
{end_of_verse}

{comment: Repeat chorus}
$cp$
),
(
  '00000000-0000-0000-0003-000000000007', '00000000-0000-0000-0000-000000000001',
  'Silent Night', 'Joseph Mohr / Franz Gruber, tr. John F. Young', 'C', 7, '🙌 02 · Wonder & Worship',
$cp${title: Silent Night}
{subtitle: Joseph Mohr / Franz Gruber, tr. John F. Young}
{key: C}

{start_of_verse: Verse 1}
[C]Silent night, holy night,
[G7]All is calm, [C]all is bright
[F]Round yon virgin [C]mother and child,
[F]Holy infant so [C]tender and mild,
[G7]Sleep in heavenly [C]peace,
[C]Sleep in [G7]heavenly [C]peace.
{end_of_verse}

{start_of_verse: Verse 2}
[C]Silent night, holy night,
[G7]Shepherds quake [C]at the sight;
[F]Glories stream from [C]heaven afar,
[F]Heavenly hosts sing [C]Alleluia!
[G7]Christ the Saviour is [C]born,
[C]Christ the [G7]Saviour is [C]born!
{end_of_verse}

{start_of_verse: Verse 3}
[C]Silent night, holy night,
[G7]Son of God, [C]love's pure light;
[F]Radiant beams from [C]Thy holy face
[F]With the dawn of re[C]deeming grace,
[G7]Jesus, Lord, at Thy [C]birth,
[C]Jesus, [G7]Lord, at Thy [C]birth.
{end_of_verse}
$cp$
)
on conflict (id) do update set
  title = excluded.title, author = excluded.author, song_key = excluded.song_key,
  sort_order = excluded.sort_order, session = excluded.session, chordpro = excluded.chordpro;

-- Song arrangements: run only this statement to refresh an existing event.
insert into public.songs (id, event_id, title, author, song_key, sort_order, session, chordpro) values
(
  '00000000-0000-0000-0003-000000000002', '00000000-0000-0000-0000-000000000001',
  '我要全心讚美', null, 'F', 2, '🎄 01 · Christmas Joy',
$cp${title: 我要全心讚美}
{key: F}
{arrangement: Verse, Chorus, Verse, Chorus, Chorus}

{start_of_verse: Verse}
[F]全心感謝，[F/A]全心讚美，[Bbmaj7]進入祢的院。
[Gm]全心頌讚，[Gm/F]獻上為祭，[Bb/C]是嘴唇的果[C7]子。
[F]在祢裡面，[F/A]一無罣慮，[Bbmaj7]喜樂滿溢。
[Gm]常常感謝，[Gm/F]不住禱告，[Bb/C]盼望在於[C7]祢。
{end_of_verse}

{start_of_chorus: Chorus}
我要[F]全心讚美，[C/E]跳舞頌揚祢[Dm]名，
在[Bb]祢殿中[Gm]一日勝過[Bb/C]在世上千[C]日；
我要[F]全心讚美，[C/E]讚美還要[Dm]讚美不停，
義人棚裡～歡呼聲永不[F]息～。
{end_of_chorus}
$cp$
),
(
  '00000000-0000-0000-0003-000000000004', '00000000-0000-0000-0000-000000000001',
  '愛是不保留', null, 'F', 4, '🎄 01 · Christmas Joy',
$cp${title: 愛是不保留}
{key: F}
{arrangement: Verse 1, Verse 2, Chorus 1, Chorus 2, Chorus 1, Chorus 2, Chorus 2}

{start_of_verse: Verse 1}
常[F]聽說世界[Am]愛沒長久
[Bb]哪裡會有愛[Csus4]無盡[C]頭
塵[Bb]俗的愛[C]只在乎[A7]曾擁[Dm]有
[Bb]一刻燦爛[C]便要走
{end_of_verse}

{start_of_verse: Verse 2}
而[F]我卻確信[Am]愛是恆久
[Bb]碰到了你[C]已無別求
無[Bb]從解釋[C]不可說[A7]明的[Dm]愛
[Bb]千秋過[Gm7]後仍長[Csus4]存不[C]朽
{end_of_verse}

{start_of_chorus: Chorus 1}
誰人[F]受痛苦[C]被懸掛[Dm]在木頭
[Bb]至高的[F]愛盡見[Gm]於刺穿[C7]的手
[Bb]看血在[C]流反映[Am]愛沒保[Dm]留
持續[Bb]不死的[Bbm]愛到萬[Csus4]世不[C]休
{end_of_chorus}

{start_of_chorus: Chorus 2}
惟求[F]奉上生[C/E]命全歸[Dm]主所有
[Bb]要將一[F]切盡獻[Gm]於我主[C7]的手
[Bb]我已決[C]定今生[Am]再沒所[Dm]求
惟望得[Bb]主稱讚[C]已足[F]夠
{end_of_chorus}
$cp$
),
(
  '00000000-0000-0000-0003-000000000005', '00000000-0000-0000-0000-000000000001',
  'Praise', null, 'A', 5, '🙌 02 · Wonder & Worship',
$cp${title: Praise}
{key: A}
{arrangement: Verse 1, Pre-Chorus, Chorus 1, Verse 2, Pre-Chorus, Chorus 2, Bridge, Chorus 2, Chorus 2}

{start_of_verse: Verse 1}
I'll [A]praise in the valley
[D]Praise on the [A]mountain
I'll [E]praise when I'm sure
[D]Praise when I'm [A]doubting
I'll [A]praise when outnumbered
[D]Praise when sur[A]rounded
'Cause [E]praise is the [D]waters
My enemies [A]drown in
{end_of_verse}

{start_of_verse: Pre-Chorus}
As [E]long as I'm breathing
[D]I've got a reason to
{end_of_verse}

{start_of_chorus: Chorus 1}
[F#m]Pra-[D]ise the [A]Lord oh my [E]soul
[F#m]Pra-[D]ise the [A]Lord oh my [E]soul
{end_of_chorus}

{start_of_chorus: Chorus 2}
[F#m]Pra-[D]ise the [A]Lord oh my [E]soul
[F#m]Pra-[D]ise the [A]Lord oh my [E]soul
[F#m]I won't be quiet
[D]My God is alive
[A]How could I [E]keep it inside
{end_of_chorus}

{start_of_verse: Verse 2}
I'll [A]praise when I feel it
I'll [D]praise when I [A]don't
I'll [E]praise 'cause I [D]know
You're still in con[A]trol
'Cause my [A]praise is a weapon
It's [D]more than a [A]sound
My [E]praise is the [D]shout
That brings Jericho [A]down
{end_of_verse}

{start_of_bridge: Bridge}
I'll [A]praise 'cause You're sovereign
[Bm]Praise 'cause You reign
[C#m]Praise 'cause You rose
And de[D]feated the grave
I'll [A]praise 'cause You're faithful
[Bm]Praise 'cause You're true
[C#m]Praise 'cause there's nobody
[D]Greater than You
{end_of_bridge}
$cp$
),
(
  '00000000-0000-0000-0003-000000000006', '00000000-0000-0000-0000-000000000001',
  'The First Noel', 'Traditional English carol', 'D', 6, '🙌 02 · Wonder & Worship',
$cp${title: The First Noel}
{subtitle: Traditional English carol}
{key: D}
{arrangement: Verse 1, Refrain, Verse 2, Refrain, Verse 3, Refrain, Verse 5, Refrain}

{start_of_verse: Verse 1}
The [D]first No[A]el the [D]angel [G]did [D]say
Was to [G]certain poor [D]shepherds in [G]fields as they [A]lay;
In [D]fields where [A]they [D]lay [G]keeping their [D]sheep,
On a [G]cold winter's [D]night that [G]was [A]so [D]deep.
{end_of_verse}

{start_of_chorus: Refrain}
No[D]el, No[A]el, No[D]el, No[G]-[D]el,
[G]Born is the [D]King of [G]Is[A]ra[D]el.
{end_of_chorus}

{start_of_verse: Verse 2}
They [D]looked [A]up and [D]saw a [G]star
[D]Shining in the [G]east beyond [D]them far;
And [D]to the [A]earth it [D]gave great [G]light,
And [D]so it con[G]tinued both [D]day [A]and [D]night.
{end_of_verse}

{start_of_verse: Verse 3}
And [D]by the [A]light of [D]that same [G]star
[D]Three wise men came from [G]country [D]far;
To [D]seek for a [A]King was [D]their in[G]tent,
And to [D]follow the [G]star wher[D]e'er [A]it [D]went.
{end_of_verse}

{start_of_verse: Verse 5}
Then [D]let us [A]all with [D]one ac[G]cord
[D]Sing praises to our [G]heavenly [D]Lord,
That [D]hath made [A]heaven and [D]earth of [G]nought,
And [D]with His [G]blood man[D]kind [A]hath [D]bought.
{end_of_verse}
$cp$
),
(
  '00000000-0000-0000-0003-000000000008', '00000000-0000-0000-0000-000000000001',
  'Holy Forever', null, 'G', 8, '🙌 02 · Wonder & Worship',
$cp${title: Holy Forever}
{key: G}
{arrangement: Verse 1, Pre-Chorus, Chorus 1, Verse 2, Chorus 1, Chorus 2, Pre-Chorus, Pre-Chorus, Chorus 1, Chorus 2, Tag}

{start_of_verse: Verse 1}
[G]A thousand generations
[C]Falling down in [G]worship
To [Em]sing the song of [D]ages to the [C]Lamb
And [G]all who've gone before us and
[C]All who will be[G]lieve
Will [Em]sing the song of [D]ages to the [C]Lamb
{end_of_verse}

{start_of_verse: Pre-Chorus}
Your [C]name is the highest
Your [D]name is the greatest
Your [Em]name stands above them [C]all
All [C]thrones and dominions
All [D]powers and positions
Your [Em]name stands above them [Am]all
{end_of_verse}

{start_of_chorus: Chorus 1}
And the angels [C]cry, [D]Holy
All creation [G]cries, [Em]Holy
You are lifted [Am]high, [D]Holy
Holy for[G]ever
{end_of_chorus}

{start_of_chorus: Chorus 2}
Hear your people [C]sing, [D]Holy
To the King of [G]Kings, [Em]Holy
You will always [Am]be, [D]Holy
Holy for[G]ever
{end_of_chorus}

{start_of_verse: Verse 2}
[G]If you've been forgiven and
[C]If you've been re[G]deemed
[Em]Sing the song for[D]ever to the [C]Lamb
[G]If you walk in freedom and
[C]If you bear His [G]name
[Em]Sing the song for[D]ever to the [C]Lamb
We'll [Em]sing the song for[D]ever and a[C]men
{end_of_verse}

{start_of_verse: Tag}
You will always [Am]be, [D]Holy
Holy for[G]ever
{end_of_verse}
$cp$
),
(
  '00000000-0000-0000-0003-000000000009', '00000000-0000-0000-0000-000000000001',
  '我向祢禱告', null, 'E', 9, '💛 03 · Hope to Carry Home',
$cp${title: 我向祢禱告}
{key: E}
{arrangement: Intro, Verse 1, Verse 2, Chorus 1, Chorus 2, Interlude 1, Interlude 2, Bridge 1, Bridge 2, Key Change, Raised Chorus, Ending}

{start_of_verse: Intro}
[E] [A] [E] [A]
{end_of_verse}

{start_of_verse: Verse 1}
[E]祢是我神 是我的[A]依傍
[F#m]在我無助困苦中 [B]祢在細聽察[E]看
[A]是我磐石[B]與拯救 [G#m]是我高臺[C#m]與詩歌
[A]祢體恤我 [B]祢保守我
{end_of_verse}

{start_of_verse: Verse 2}
[E]祢是我神 是我的[Amaj7]依傍
[F#m]在我無助困苦中 [B]祢在細聽察[E]看
[Amaj7]是我能力[B7/D#]與保障 [G#m7]是我盾牌[C#m7]與幫助
[F#m]祢應許我 [Dmaj7]祢在掌舵 [B] [B7]
{end_of_verse}

{start_of_chorus: Chorus 1}
我向[E]祢禱告 縱使我[G#m7]軟弱
我雖[C#m7]失信 祢仍[Bm]然可[E]信
面對的[Amaj7]山嶺那麼[B]高
路徑[G#m7]艱難如[C#m7]沒去路
但[F#m]信靠祢 祢定會[B]開路
{end_of_chorus}

{start_of_chorus: Chorus 2}
向世[E]界宣告 祢是我[G#m7]盼望
我心[C#m7]相信 靠著[Bm]祢(終會)得[E7]勝
讓祢的[A]手替我[B]爭戰
奉[G#m7]祢的名成[C#m7]就美事
一心[F#m7]倚靠祢 [B]遵行祢旨意
{end_of_chorus}

{start_of_verse: Interlude 1}
[Amaj7] [C#m7] [Amaj7] [B]
{end_of_verse}

{start_of_verse: Interlude 2}
[Amaj7] [B] [Amaj7] [B7]
{end_of_verse}

{start_of_bridge: Bridge 1}
[A]我看著[B/A]眾山嶺 [G#m7]吩咐它們[C#m7]挪開
在[A]祢並沒[B]有難成的[E]事
[A]祢教導[B/A]我禱告 [G#m7]要帶著信心[C#m7]宣告
相[A]信祢定[F#m7]會聽[B]到
{end_of_bridge}

{start_of_bridge: Bridge 2}
[A]我看著[B/A]眾山嶺 [G#m7]吩咐它們[C#m7]挪開
在[A]祢並沒[B]有難成的[E]事
[A]祢教導[B/A]我禱告 [G#m7]要帶著權柄[C#m7]宣告
相[A]信祢定[F#m7]會聽[B]到
{end_of_bridge}

{start_of_verse: Key Change}
{comment: Raise the key by one semitone.}
[C]
{end_of_verse}

{start_of_chorus: Raised Chorus}
向世[F]界宣告 祢是我[Am7]盼望
我心[Dm7]相信 靠著[Cm]祢(終會)得[F7]勝
讓祢的[Bb]手替我[C]爭戰
奉[Am7]祢的名成[Dm]就美事
一心[Gm7]倚靠祢 [C]遵行祢旨[Dm7]意
一心[Gm7]倚靠祢 [C]神蹟必可[F]看見
{end_of_chorus}

{start_of_verse: Ending}
讓祢的[Bb]手替我[C7]爭戰
奉[Am7]祢的名成[Dm]就美事
只[Gm7]想看見 我只[C]想看見 祢[Bb/C]旨意彰[F]顯
{end_of_verse}
$cp$
),
(
  '00000000-0000-0000-0003-000000000010', '00000000-0000-0000-0000-000000000001',
  'What a Beautiful Name', null, 'D', 10, '💛 03 · Hope to Carry Home',
$cp${title: What a Beautiful Name}
{key: D}
{arrangement: Verse 1, Chorus 1, Verse 2, Chorus 2, Bridge 1, Bridge 2, Chorus 3, Tag, Tag}

{start_of_verse: Verse 1}
[D]You were the Word at the beginning
One with [G]God the [Bm]Lord most [A]High
[Bm]Your hidden glory in cre[D]ation
Now re[G]vealed in [Bm]You our [A]Christ
{end_of_verse}

{start_of_chorus: Chorus 1}
What a beautiful Name it [D]is
What a beautiful Name it [A]is
The Name of [Bm]Jesus [A]Christ my [G]King
What a beautiful Name it [D]is
Nothing compares to [A]this
What a beautiful Name it [Bm]is, the [A]Name of [G]Jesus
{end_of_chorus}

{start_of_verse: Verse 2}
[D]You didn't want heaven without us
So Jesus [G]You brought [Bm]heaven [A]down
[Bm]My sin was great, Your [A]love was [D]greater
What could [G]sepa[Bm]rate us [A]now
{end_of_verse}

{start_of_bridge: Bridge 1}
Death could not hold [G]You, the veil tore be[A]fore You
You silenced the [Bm]boast of sin and [F#m]grave
The heavens are [G]roaring, the praise of Your [A]glory
For You are [Bm]raised to life a[F#m]gain
{end_of_bridge}

{start_of_bridge: Bridge 2}
You have no [G]rival, You have no [A]equal
Now and for[Bm]ever God You [F#m]reign
Yours is the [G]Kingdom, Yours is the [A]glory
Yours is the [Bm]Name above all [A]names
{end_of_bridge}

{start_of_chorus: Chorus 2}
{comment: Sing the Wonderful variation of Chorus 1.}
{end_of_chorus}

{start_of_chorus: Chorus 3}
{comment: Sing the Powerful variation of Chorus 1.}
{end_of_chorus}

{start_of_verse: Tag}
{comment: Repeat the closing line of Chorus 3.}
{end_of_verse}
$cp$
),
(
  '00000000-0000-0000-0003-000000000011', '00000000-0000-0000-0000-000000000001',
  'Joy to the World', 'Isaac Watts / arr. Lowell Mason', 'D', 11, '💛 03 · Hope to Carry Home',
$cp${title: Joy to the World}
{subtitle: Isaac Watts / arr. Lowell Mason}
{key: D}
{arrangement: Verse 1, Verse 2, Verse 3, Verse 4}

{start_of_verse: Verse 1}
[D]Joy to the [G]world, the [A]Lord is [D]come!
Let earth re[G]ceive her [A]King;
[D]Let every heart prepare Him room,
And heaven and nature sing,
And [A]heaven and nature sing,
[D]And [G]heaven, and [D]heaven, and [A]nature [D]sing.
{end_of_verse}

{start_of_verse: Verse 2}
[D]Joy to the [G]earth, the [A]Saviour [D]reigns!
Let all their [G]songs em[A]ploy;
[D]While fields and floods, rocks, hills, and plains
Repeat the sounding joy,
Re[A]peat the sounding joy,
[D]Re[G]peat, re[D]peat the [A]sounding [D]joy.
{end_of_verse}

{start_of_verse: Verse 3}
[D]No more let [G]sins and [A]sorrows [D]grow,
Nor thorns in[G]fest the [A]ground;
[D]He comes to make His blessings flow
Far as the curse is found,
Far [A]as the curse is found,
[D]Far [G]as, far [D]as the [A]curse is [D]found.
{end_of_verse}

{start_of_verse: Verse 4}
[D]He rules the [G]world with [A]truth and [D]grace,
And makes the [G]nations [A]prove
[D]The glories of His righteousness,
And wonders of His love,
And [A]wonders of His love,
[D]And [G]wonders, [D]wonders, [A]of His [D]love.
{end_of_verse}
$cp$
)
on conflict (id) do update set chordpro = excluded.chordpro
where songs.event_id = excluded.event_id;

insert into public.event_state (event_id) values ('00000000-0000-0000-0000-000000000001')
on conflict (event_id) do nothing;

-- Hosts are not seeded here (this repository is public). Copy supabase/hosts.example.sql to
-- supabase/hosts.local.sql (git-ignored), fill in the names and run it in the SQL editor.
