# frozen_string_literal: true

# Renders the public About and Contact pages. About is also the root page.
class StaticPagesController < ApplicationController
  # GET / and GET /about
  # @return [void]
  def about; end

  # GET /contact
  # @return [void]
  def contact; end
end
