# ltcodes

Checks Lithuanian personal codes, company codes, VAT numbers and IBANs. A small Crystal shard without dependencies.

## Installation

Add this to your `shard.yml` and run `shards install`:

```yaml
dependencies:
  ltcodes:
    github: ello-lithuania/ltcodes.cr
```

## Usage

```crystal
require "ltcodes"

LtCodes.personal_code?("33309240064")    # => true
LtCodes.birth_date("33309240064")        # => 1933-09-24 00:00:00 UTC
LtCodes.company_code?("110003978")       # => true
LtCodes.vat?("LT119511515")              # => true
LtCodes.iban?("LT12 1000 0111 0100 1000") # => true
```

A valid check digit only proves that a code is well formed, not that it was issued to
anyone. Everything is worked out locally, nothing is sent anywhere.

## Development

Run the tests with `crystal spec`.

## About

Made by [Kokybiška svetainė](https://kokybiskasvetaine.lt/), a web developer from Lithuania. MIT licence.
