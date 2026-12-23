require "./spec_helper"

class EscapingPage
  include HTML::Builder

  def initialize(@io : IO)
  end

  def render(value : String)
    input(value: value, style: {color: value}, data: {x: value}, on: {click: value})
  end
end

describe "attribute escaping" do
  it "escapes attribute values for HTML" do
    io = IO::Memory.new
    EscapingPage.new(io).render(%q(Acme" onfocus="alert(1)))
    out = io.to_s
    out.should contain(%q(value="Acme&quot; onfocus=&quot;alert(1)"))
    out.should contain(%q(data-x="Acme&quot; onfocus=&quot;alert(1)"))
    out.should contain(%q(onclick="Acme&quot; onfocus=&quot;alert(1)"))
    out.should contain(%q(style="color: Acme&quot; onfocus=&quot;alert(1);"))
    out.should_not contain("\\")
  end

  it "keeps backslashes and interpolation markers literal" do
    io = IO::Memory.new
    EscapingPage.new(io).render(%q(a\b #{c}))
    io.to_s.should contain(%q(value="a\b #{c}"))
  end
end
