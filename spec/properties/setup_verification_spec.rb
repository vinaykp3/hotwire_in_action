require 'rails_helper'

RSpec.describe "Test Setup Verification" do
  it "has Rantly property_of available" do
    expect(respond_to?(:property_of)).to be true
  end

  it "runs property tests with minimum 100 trials" do
    count = 0
    property_of { integer }.check { |_| count += 1 }
    expect(count).to be >= 100
  end

  it "has FactoryBot syntax methods available" do
    expect(respond_to?(:build)).to be true
    expect(respond_to?(:create)).to be true
  end

  it "has Shoulda Matchers configured" do
    expect(Shoulda::Matchers.configuration).not_to be_nil
  end
end
