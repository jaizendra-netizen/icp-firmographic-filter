# icp-firmographic-filter

A small Ruby command-line tool and library that checks a list of companies against the firmographic rules of your ideal customer profile and says why
each company fails. Write the rules as a headcount range, allowed countries, allowed industries and a minimum revenue; every company comes back PASS or
FAIL with each broken rule named. A missing value counts as a failure ("employees missing"), so gaps in your data show up instead of passing silently.
Offline, deterministic. Background: [firmographics](https://www.onegtmlab.dev/glossary/firmographics).
Built by [OneGTMLab](https://www.onegtmlab.dev/glossary/firmographics) (GTM engineering for B2B teams).

## Install

```bash
gem install icp-firmographic-filter
```

## Use

`companies.csv` needs a `name` column plus the columns your rules use: `employees`, `country`, `industry`, `revenue`.

```csv
name,employees,country,industry,revenue
Acme,120,US,Software,5000000
Beta,12,US,Software,900000
Cobalt,300,DE,Fintech,"20,000,000"
Delta,,US,Retail,100
```

```bash
icp-firmographic-filter companies.csv --employees 50-500 --countries US,CA --industries "Software,Fintech" --revenue-min 1000000
```

```
Acme               PASS
Beta               FAIL  employees 12 below 50; revenue 900000 below 1000000
Cobalt             FAIL  country DE not allowed
Delta              FAIL  employees missing; industry Retail not allowed; revenue 100 below 1000000
1 of 4 pass
```

Ranges: `50-500`, `50-` (50 or more) and `-500` (up to 500). Countries and industries are matched exactly, ignoring case, against the values in your CSV.
A rule you leave out is not checked. A bad option or a missing file stops with `error: ...` and exit code 1; no arguments prints usage and exits 2.

## Test

```bash
ruby test/run.rb
```

MIT licence.
