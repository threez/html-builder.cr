require "html"
require "./builder/tags"

# DSL module for building HTML. Include in a class that has `@io : IO`.
module HTML::Builder
  VERSION      = "0.1.8"
  INDENT_CACHE = Array.new(33) { |i| "  " * i }
  # Whitespace is significant inside these tags, so their content is written
  # without indentation and line breaks.
  VERBATIM_TAGS = %i[pre textarea]
  @indent : Int32 = 0
  @verbatim : Bool = false

  def doctype(doctype_attr = "html")
    @io << "<!DOCTYPE "
    @io << doctype_attr
    @io << ">\n"
  end

  private def write_indent : Nil
    return if @verbatim
    if cached = INDENT_CACHE[@indent]?
      @io << cached
    else
      @indent.times { @io << "  " }
    end
  end

  private def write_newline : Nil
    @io << '\n' unless @verbatim
  end

  # Yields between the start and the end tag of *name*.
  private def write_content(name : Symbol, &) : Nil
    if VERBATIM_TAGS.includes?(name)
      # HTML parsers drop a newline directly after the start tag. Writing it
      # keeps content that itself begins with a newline intact.
      @io << '\n'
      outer = @verbatim
      @verbatim = true
      yield
      @verbatim = outer
    else
      write_newline
      @indent += 1
      yield
      @indent -= 1
      write_indent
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
    @io << '>'
    write_content(_name) { yield }
    @io << "</"
    @io << _name
    @io << '>'
    write_newline
  end

  def tag(_name : Symbol, **attributes)
    write_indent
    @io << '<'
    @io << _name
    tag_attributes(**attributes)
    @io << "></"
    @io << _name
    @io << '>'
    write_newline
  end

  def tag_empty(_name : Symbol, **attributes)
    write_indent
    @io << '<'
    @io << _name
    tag_attributes(**attributes)
    @io << '>'
    write_newline
  end

  def text(txt : String?)
    if txt
      write_indent
      HTML.escape(txt, @io)
      write_newline
    end
  end

  def raw(raw_data : String?)
    if raw_data
      write_indent
      @io << raw_data
      write_newline
    end
  end

  def raw(io : IO)
    write_indent
    IO.copy(io, @io)
    write_newline
  end

  {{ run("./builder/dsl") }}
end
