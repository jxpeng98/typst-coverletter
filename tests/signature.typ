// Signature closing and 1.1.0 API test: exercises closing.signature,
// default repeat-header: true with explicit false override, tighter
// recipient-line-spacing rhythm tokens, heading-1-size default/override,
// layout.paper, and PDF metadata.
#import "../modernpro-coverletter.typ": *

#assert.eq(resolve-letter-config().repeat-header, true)
#assert.eq(resolve-letter-config(layout: (repeat-header: false)).repeat-header, false)
#assert.eq(resolve-letter-config(layout: (paper: "us-letter")).paper, "us-letter")
#assert.eq(resolve-letter-config().heading-1-size, 12pt)
#assert.eq(resolve-letter-config(theme: (heading-1-size: 13pt)).heading-1-size, 13pt)
#assert.eq(resolve-letter-config(preset: "compact").recipient-line-spacing, 0.45em)
#assert.eq(resolve-letter-config().recipient-line-spacing, 0.55em)
#assert.eq(resolve-letter-config(preset: "relaxed").recipient-line-spacing, 0.7em)
#assert.eq(resolve-letter-config(layout: (recipient-line-spacing: 0.4em)).recipient-line-spacing, 0.4em)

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
    role: [Chair, Fictional Search Committee],
    department: [School of Speculative Policy],
    organization: [Placeholder Institute],
    address: [Demo Harbour, Exampleland],
    date: [1 Imaginarymonth 20ZZ],
    subject: [Application for Lecturer in Speculative Governance],
    greeting: [Dear Professor Demo and Members of the Fictional Committee,],
  ),
  closing: (
    salutation: [Yours sincerely,],
    signature: image("assets/signature.svg", height: 1.1cm),
    supplements: ([Enclosure: Curriculum vitae],),
  ),
)

I am applying for the fictional Lecturer in Speculative Governance position at
Placeholder Institute. This test verifies that `closing.signature` renders a
left-aligned signature image between the salutation and the typed name while
preserving the single-page layout and masthead geometry.

Thank you for considering this sample application. I would welcome a
hypothetical discussion of how my research and teaching could contribute to
the fictional School.

#context {
  assert(calc.abs(page.width - 210mm) < 0.01pt)
  assert(calc.abs(page.height - 297mm) < 0.01pt)
}
