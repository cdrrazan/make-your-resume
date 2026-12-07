# frozen_string_literal: true

# Builds a table cell holding a text field wired to bootstrap-datepicker
# (+yyyy-mm-dd+ format, closes on pick).
#
# This file defines a top-level method rather than a concern module, and no
# view calls it at the moment; the resume forms set +data-provide+ directly.
#
# @param form [ActionView::Helpers::FormBuilder] the form the field belongs to
# @param field [Symbol] the attribute to edit
# @return [ActiveSupport::SafeBuffer] the +<td>+ with the text field inside
def datepicker_input(form, field)
  content_tag :td, data: { :provide => 'datepicker', 'date-format' => 'yyyy-mm-dd', 'date-autoclose' => 'true' } do
    form.text_field field, class: 'form-control', placeholder: 'YYYY-MM-DD'
  end
  end
