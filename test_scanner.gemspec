# test_scanner.gemspec
# This file tests the scanner's ability to detect missing vs existing packages

Gem::Specification.new do |spec|
  spec.name          = "test_scanner"
  spec.version       = "1.0.0"
  spec.authors       = ["Test Author"]
  spec.email         = ["test@example.com"]
  spec.summary       = "Test gemspec file for scanner validation"
  spec.description   = "A test gemspec to validate dependency confusion scanner"
  spec.homepage      = "https://github.com/test/test_scanner"
  spec.license       = "MIT"

  # ========== RUNTIME DEPENDENCIES (spec.add_dependency) ==========
  
  # ✅ EXISTING packages - Scanner should NOT flag these
  spec.add_dependency "rails", "~> 7.0"              # Exists on RubyGems - should NOT be flagged
  spec.add_dependency "sqlite3", ">= 1.4"            # Exists on RubyGems - should NOT be flagged  
  spec.add_dependency "bundler"                       # Exists on RubyGems - should NOT be flagged (no version)
  spec.add_dependency "rake", ">= 12.0"              # Exists on RubyGems - should NOT be flagged
  spec.add_dependency "activerecord", "~> 7.0"       # Exists on RubyGems - should NOT be flagged
  spec.add_dependency "json", "*"                    # Exists on RubyGems - should NOT be flagged (wildcard version)
  spec.add_dependency "rchardet"                     # Exists on RubyGems - should NOT be flagged
  
  # ❌ NON-EXISTING packages - Scanner SHOULD flag these as CRITICAL
  spec.add_dependency "fake_missing_gem_12345"       # Does NOT exist - should be flagged as CRITICAL
  spec.add_dependency "nonexistent_runtime_dep"      # Does NOT exist - should be flagged as CRITICAL  
  spec.add_dependency "my_private_company_gem"       # Does NOT exist - should be flagged as CRITICAL
  spec.add_dependency "super_secret_internal_lib", ">= 1.0"  # Does NOT exist - should be flagged as CRITICAL
  
  # ========== DEVELOPMENT DEPENDENCIES (spec.add_development_dependency) ==========
  
  # ✅ EXISTING packages - Scanner should NOT flag these  
  spec.add_development_dependency "rspec", "~> 3.0"  # Exists on RubyGems - should NOT be flagged
  spec.add_development_dependency "bundler"           # Exists on RubyGems - should NOT be flagged
  spec.add_development_dependency "rake"              # Exists on RubyGems - should NOT be flagged
  spec.add_development_dependency "pry", ">= 0"      # Exists on RubyGems - should NOT be flagged
  
  # ❌ NON-EXISTING packages - Scanner SHOULD flag these as HIGH (since our filter removes GEMSPEC_DEV)
  # Note: These will be filtered out by our output filter, but good to test detection
  spec.add_development_dependency "fake_test_helper"  # Does NOT exist - should be detected but filtered out
  spec.add_development_dependency "missing_dev_tool"  # Does NOT exist - should be detected but filtered out
  spec.add_development_dependency "internal_test_gem" # Does NOT exist - should be detected but filtered out

  spec.files = Dir["{lib}/**/*", "LICENSE", "Rakefile", "README.md"]
  spec.require_paths = ["lib"]
end

# EXPECTED SCANNER RESULTS:
#
# ✅ Should be flagged as CRITICAL (runtime dependencies that don't exist):
# - GEMSPEC_RUNTIME:fake_missing_gem_12345
# - GEMSPEC_RUNTIME:nonexistent_runtime_dep  
# - GEMSPEC_RUNTIME:my_private_company_gem
# - GEMSPEC_RUNTIME:super_secret_internal_lib
#
# ✅ Should NOT be flagged (existing packages):
# - rails, sqlite3, bundler, rake, activerecord, json, rchardet, rspec, pry
#
# ✅ Should be detected but filtered out by our output filter (dev dependencies):
# - GEMSPEC_DEV:fake_test_helper (filtered out)
# - GEMSPEC_DEV:missing_dev_tool (filtered out)  
# - GEMSPEC_DEV:internal_test_gem (filtered out)
#
# TOTAL EXPECTED IN FINAL OUTPUT: 4 CRITICAL findings (only runtime dependencies)
