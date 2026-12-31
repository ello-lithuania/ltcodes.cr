require "./spec_helper"

describe LtCodes do
  it "checks personal codes" do
    LtCodes.personal_code?("33309240064").should be_true
    LtCodes.personal_code?("90000000009").should be_true
    ["33309240164", "33313240064", "3330924006", "00000000000", ""].each do |bad|
      LtCodes.personal_code?(bad).should be_false
    end
  end

  it "reads the date of birth" do
    LtCodes.birth_date("33309240064").should eq(Time.utc(1933, 9, 24))
    LtCodes.birth_date("90000000009").should be_nil
  end

  it "checks company codes" do
    ["110003978", "123033512", "121215434", "112021238"].each do |code|
      LtCodes.company_code?(code).should be_true
    end
    ["110003979", "12303351", "abcdefghi"].each do |bad|
      LtCodes.company_code?(bad).should be_false
    end
  end

  it "checks VAT numbers" do
    ["LT119511515", "119511515", "LT100001919017", "lt 100001919017"].each do |number|
      LtCodes.vat?(number).should be_true
    end
    ["LT100001919018", "LT119511516", "DE119511515", "LT"].each do |bad|
      LtCodes.vat?(bad).should be_false
    end
  end

  it "checks IBANs" do
    ["LT121000011101001000", "LT12 1000 0111 0100 1000", "lt121000011101001000"].each do |number|
      LtCodes.iban?(number).should be_true
    end
    ["LT121000011101001001", "DE121000011101001000", "LT12"].each do |bad|
      LtCodes.iban?(bad).should be_false
    end
  end
end
