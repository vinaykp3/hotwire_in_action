# Configure Rantly for property-based testing
# Minimum 100 trials per property test (Rantly default via RANTLY_COUNT env var)
# Set RANTLY_COUNT to override the default of 100 trials
ENV['RANTLY_COUNT'] ||= '100'
