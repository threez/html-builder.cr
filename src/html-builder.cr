require "html"
require "./builder/tags"

# DSL module for building HTML. Include in a class that has `@io : IO`.
module HTML::Builder
  VERSION      = "0.1.8"
  INDENT_CACHE = Array.new(33) { |i| "  " * i }
  @indent : Int32 = 0

  def doctype(doctype_attr = "html")
    @io << "<!DOCTYPE "
    @io << doctype_attr
    @io << ">\n"
  end

  private def write_indent : Nil
    if cached = INDENT_CACHE[@indent]?
      @io << cached
    else
      @indent.times { @io << "  " }
    end
  end

  private def attribute_value(value) : Nil
    @io << '"'
    HTML.escape(value.to_s, @io)
    @io << '"'
  end

  def tag_attributes(**attributes)
    attributes.each do |key, value|
      if name = HTML::Builder::AttributeNames[key]?
        key = name
      end

      if value.is_a? Hash || value.is_a? NamedTuple
        case key
        when :style
          @io << " "
          @io << key.to_s
          @io << "=\""
          value.each do |key2, value2|
            HTML.escape(key2.to_s, @io)
            @io << ": "
            HTML.escape(value2.to_s, @io)
            @io << ";"
          end
          @io << "\""
        when :on
          value.each do |key2, value2|
            if value2
              @io << " on"
              @io << key2.to_s
              @io << "="
              attribute_value(value2)
            end
          end
        else
          value.each do |key2, value2|
            if value2
              @io << " "
              @io << key.to_s
              @io << "-"
              @io << key2.to_s
              @io << "="
              attribute_value(value2)
            end
          end
        end
      elsif value
        @io << " "
        @io << key.to_s
        @io << "="
        attribute_value(value)
      end
    end
  end

  def tag(_name : Symbol, **attributes, &)
    write_indent
    @io << '<'
    @io << _name
    tag_attributes(**attributes)
    @io << ">\n"
    @indent += 1
    yield
    @indent -= 1
    write_indent
    @io << "</"
    @io << _name
    @io << ">\n"
  end

  def tag(_name : Symbol, **attributes)
    write_indent
    @io << '<'
    @io << _name
    tag_attributes(**attributes)
    @io << "></"
    @io << _name
    @io << ">\n"
  end

  def tag_empty(_name : Symbol, **attributes)
    write_indent
    @io << '<'
    @io << _name
    tag_attributes(**attributes)
    @io << ">\n"
  end

  def text(txt : String?)
    if txt
      write_indent
      HTML.escape(txt, @io)
      @io << "\n"
    end
  end

  def raw(raw_data : String?)
    if raw_data
      write_indent
      @io << raw_data
      @io << "\n"
    end
  end

  def raw(io : IO)
    write_indent
    IO.copy(io, @io)
    @io << "\n"
  end

  {{ run("./builder/dsl") }}
end
