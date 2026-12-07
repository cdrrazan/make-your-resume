# Lets specs call create/build without the FactoryBot prefix.
RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
end
