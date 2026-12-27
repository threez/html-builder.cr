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
end
