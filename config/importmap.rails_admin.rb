pin "rails_admin", preload: true
pin "rails_admin/src/rails_admin/base", to: "https://ga.jspm.io/npm:rails_admin@3.3.1/src/rails_admin/base.js"
pin "@hotwired/turbo", to: "https://ga.jspm.io/npm:@hotwired/turbo@7.3.0/dist/turbo.es2017-esm.js"
pin "@hotwired/turbo-rails", to: "https://ga.jspm.io/npm:@hotwired/turbo-rails@7.3.0/app/javascript/turbo/index.js"
pin "@popperjs/core", to: "https://ga.jspm.io/npm:@popperjs/core@2.11.8/dist/esm/popper.js"
pin "@rails/actioncable/src", to: "https://ga.jspm.io/npm:@rails/actioncable@7.2.400/src/index.js"
pin "@rails/ujs", to: "https://ga.jspm.io/npm:@rails/ujs@6.1.710/lib/assets/compiled/rails-ujs.js"
pin "bootstrap", to: "https://ga.jspm.io/npm:bootstrap@5.3.9/dist/js/bootstrap.esm.js"
pin "flatpickr", to: "https://ga.jspm.io/npm:flatpickr@4.6.13/dist/esm/index.js"
pin "jquery", to: "https://ga.jspm.io/npm:jquery@3.8.0/dist/jquery.js"
# A directory prefix, so it must not be modulepreloaded (that would request the bare folder URL).
pin "jquery-ui/", to: "https://ga.jspm.io/npm:jquery-ui@1.13.3/", preload: false
