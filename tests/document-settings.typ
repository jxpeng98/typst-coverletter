#import "../modernpro-coverletter.typ": coverletter, statement

#let is-statement = sys.inputs.at("kind", default: "letter") == "statement"
#let profile = (name: [#text(black)[Dr. Jane] *Doe*],)
#set page("us-letter")
#set document(author: "Fictional Author") if is-statement
#set document(title: [Application]) if not is-statement
#show: if is-statement {
  statement.with(profile: profile, title: [#text(black)[Teaching] Statement])
} else {
  coverletter.with(profile: profile)
}

Sample body.

#context {
  assert(calc.abs(page.width - 8.5in) < 0.01pt)
  assert(calc.abs(page.height - 11in) < 0.01pt)
  assert.eq(document.author, if is-statement { ("Fictional Author",) } else { ("Dr. Jane Doe",) })
  assert.eq(document.title.text, if is-statement { "Dr. Jane Doe — Teaching Statement" } else { "Application" })
}
