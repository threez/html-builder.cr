require "./spec_helper"

class RenderingPage
  include HTML::Builder

  def initialize(@io : IO)
  end

  def nested(depth : Int32) : Nil
    if depth == 0
      text "deep"
    else
      div { nested(depth - 1) }
    end
  end

  def preformatted(value : String) : Nil
    div do
      textarea(name: "bio") { text value }
      pre { code { text value } }
      tag(:textarea, name: "raw") { raw value }
      para { text "after" }
    end
  end
end

private def render(& : RenderingPage ->) : String
  String.build { |io| yield RenderingPage.new(io) }
end

describe "rendering" do
  it "nests deeper than the indentation cache" do
    out = render(&.nested(40))
    out.should contain("#{"  " * 40}deep\n")
    out.scan("</div>").size.should eq(40)
  end

  it "does not add whitespace to the content of pre and textarea" do
    # HTML parsers drop the one newline directly after these start tags.
    render(&.preformatted("a\n b")).should eq(<<-HTML)
      <div>
        <textarea name="bio">
      a
       b</textarea>
        <pre>
      <code>a
       b</code></pre>
        <textarea name="raw">
      a
       b</textarea>
        <p>
          after
        </p>
      </div>

      HTML
  end
end
