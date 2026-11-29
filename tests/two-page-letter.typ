// Two-page cover letter test: centred header, justified text, long subject,
// two enclosures, and enough fictional body text to span two pages cleanly.
// Optional --input paper=us-letter (default: a4).
#import "../modernpro-coverletter.typ": *

#let paper = sys.inputs.at("paper", default: "a4")

#show: coverletter.with(
  profile: (
    name: [Dr. Nova Placeholder],
    role: [Lecturer in Speculative Systems],
    address: [Sample City, Exampleland],
    contacts: (
      (text: [nova\@candidate.invalid], link: "mailto:nova@candidate.invalid"),
      (text: [nova.candidate.invalid], link: "https://nova.candidate.invalid"),
      (text: [Fictional ID~0000-0000], link: "https://registry.example.invalid/0000-0000"),
    ),
  ),
  recipient: (
    name: [Professor Taylor Demo],
    role: [Chair, Fictional Faculty Search Committee],
    department: [Department of Speculative Policy and Institutional Design],
    organization: [Placeholder Institute of Exampleland],
    address: [14 Demo Harbour Road, Sample City, Exampleland],
    postcode: [EX4 2PL],
    date: [15 Imaginarymonth 20ZZ],
    subject: [Application for Associate Professor of Speculative Systems, Fictional Governance Architecture, and Counterfactual Policy Design (Ref. EX-20ZZ-409)],
    greeting: [Dear Professor Demo and Members of the Fictional Search Committee,],
  ),
  layout: (
    header-style: "centered",
    justify: true,
    paper: paper,
  ),
  closing: (
    salutation: [Yours sincerely,],
    supplements: (
      [Enclosure 1: Curriculum vitae],
      [Enclosure 2: Fictional research and teaching dossier],
    ),
  ),
)

I am writing to apply for the fictional position of Associate Professor of
Speculative Systems, Fictional Governance Architecture, and Counterfactual
Policy Design at the Placeholder Institute of Exampleland. I currently serve as
Lecturer in Speculative Systems at Exampleland University, where I direct the
Placeholder Systems Lab. Across research, teaching, and academic service, my
work investigates how imaginary public institutions evaluate simulated decision
engines while maintaining legible procedures for review and accountability.

My fictional research programme brings together synthetic institutional audits,
counterfactual field trials, and staged participatory workshops. In my most
recent simulated study, twelve sample-service teams reviewed a hypothetical
eligibility engine under two competing documentation protocols. Teams given
structured model records surfaced twice as many fabricated boundary failures
as teams given summary scorecards alone, while documenting disagreements in a
format that imaginary appeal panels could inspect later. This finding shaped
my current monograph project on comparative oversight instruments across
Exampleland's municipal agencies.

At Placeholder Institute, I would expand this invented agenda along two
complementary tracks. First, I plan to establish a longitudinal benchmark of
simulated procurement reviews, comparing internal compliance checklists,
external audit boards, and participatory review panels across recurring
hypothetical policy domains. Second, I aim to collaborate with colleagues in
Speculative Policy on lightweight documentation standards that allow smaller
imaginary agencies to inspect automated recommendations without specialised
infrastructure. Both tracks are designed to support doctoral researchers and
produce reusable fictional instruments for the wider field.

Teaching and mentorship are central to how I understand scholarship. At
Exampleland University, I designed and convened Speculative Research Methods
for graduate students alongside an undergraduate studio on Fictional Evidence
and Public Reasoning. In both courses, students begin with concrete imaginary
policy dilemmas and introduce quantitative or qualitative tools only when those
tools clarify the underlying institutional question. Over the past four
invented academic years, I have supervised fourteen master's dissertations and
three doctoral candidates whose projects span synthetic audit design, staged
deliberative trials, and archival analysis of fictional regulations.

At Placeholder Institute, I would be eager to contribute to the core curriculum
in Speculative Governance while developing an advanced seminar on Comparative
Oversight Systems. I am particularly drawn to the Department's studio-based
methods sequence, where students partner with imaginary civic organisations to
prototype evaluation protocols. My existing case library of simulated
municipal tenders and redacted sample dossiers could be adapted immediately for
capstone teams, giving students realistic but entirely fictional artefacts to
interrogate from problem formulation through final reporting.

Beyond the classroom, I have contributed to institutional governance as chair
of the Exampleland University Synthetic Ethics Panel and as an associate editor
for the _Journal of Speculative Systems_. In those roles, I led a revision of
our fictional peer-review guidelines to encourage transparent reporting of null
and negative outcomes, and I co-organised an annual workshop connecting early
career researchers with imaginary policy practitioners from across Sample City.
I value collegial departments that treat methodological pluralism and rigorous
mentorship as shared responsibilities rather than individual obligations.

The Placeholder Institute's distinctive combination of theoretical depth,
applied studio teaching, and engagement with Exampleland's imaginary public
sector makes it an ideal home for the next stage of my career. I have enclosed
my curriculum vitae together with a fictional research and teaching dossier
summarising representative projects and syllabi. Thank you for your time and
consideration; I would greatly welcome the opportunity to discuss how my
programme could contribute to the Department.
