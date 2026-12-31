# Checks Lithuanian personal codes, company codes, VAT numbers and IBANs.
#
# A valid check digit only proves that a code is well formed, not that it was
# issued to anyone. Everything is worked out locally, nothing is sent
# anywhere.
module LtCodes
  extend self

  VERSION = "1.0.0"

  # Is this a well-formed personal code (*asmens kodas*)?
  #
  # ```
  # LtCodes.personal_code?("33309240064") # => true
  # ```
  def personal_code?(code : String) : Bool
    digits = digits(code, 11)
    return false unless digits && check_digit(digits) == digits.last
    digits.first == 9 || !birth_date(code).nil?
  end

  # Date of birth written in a personal code, or `nil` when there is none.
  def birth_date(code : String) : Time?
    digits = digits(code, 11)
    return unless digits
    century = case digits.first
              when 1, 2 then 1800
              when 3, 4 then 1900
              when 5, 6 then 2000
              else           return
              end
    year = century + digits[1] * 10 + digits[2]
    month = digits[3] * 10 + digits[4]
    day = digits[5] * 10 + digits[6]
    return unless 1 <= month <= 12 && 1 <= day <= Time.days_in_month(year, month)
    Time.utc(year, month, day)
  end

  # Is this a well-formed nine-digit company code (*įmonės kodas*)?
  #
  # ```
  # LtCodes.company_code?("110003978") # => true
  # ```
  def company_code?(code : String) : Bool
    digits = digits(code, 9)
    !digits.nil? && check_digit(digits) == digits.last
  end

  # Is this a well-formed VAT number (*PVM mokėtojo kodas*)? The `LT` prefix
  # may be left out.
  #
  # ```
  # LtCodes.vat?("LT119511515") # => true
  # ```
  def vat?(number : String) : Bool
    text = compact(number).lchop("LT")
    digits = digits(text, 9) || digits(text, 12)
    return false unless digits
    digits[-2] == 1 && check_digit(digits) == digits.last
  end

  # Is this a well-formed Lithuanian IBAN? Spaces are allowed.
  #
  # ```
  # LtCodes.iban?("LT12 1000 0111 0100 1000") # => true
  # ```
  def iban?(number : String) : Bool
    text = compact(number)
    return false unless text.matches?(/\ALT[0-9]{18}\z/)
    (text[4..] + "2129" + text[2, 2]).each_char.reduce(0) { |rest, char| (rest * 10 + char.to_i) % 97 } == 1
  end

  private def compact(text : String) : String
    text.gsub(/[\s-]/, "").upcase
  end

  private def digits(text : String, size : Int32) : Array(Int32)?
    clean = compact(text)
    return unless clean.size == size && clean.each_char.all?(&.ascii_number?)
    clean.each_char.map(&.to_i).to_a
  end

  # All four kinds of code share one algorithm: weights 1 to 9 repeat, and if
  # the remainder is 10 the weights are shifted by two.
  private def check_digit(digits : Array(Int32)) : Int32
    first = remainder(digits, 0)
    first == 10 ? remainder(digits, 2) % 10 : first
  end

  private def remainder(digits : Array(Int32), shift : Int32) : Int32
    digits[0...-1].each_with_index.sum { |digit, index| digit * ((index + shift) % 9 + 1) } % 11
  end
end
