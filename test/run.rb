# frozen_string_literal: true

require_relative '../lib/icp_firmographic_filter'
$fail = 0
def check(name, ok)
  puts "#{ok ? 'ok  ' : 'FAIL'} #{name}"
  $fail += 1 unless ok
end
F = IcpFirmographicFilter
csv = "name,employees,country,industry,revenue\nAcme,120,US,Software,5000000\nBeta,12,US,Software,900000\nCobalt,300,DE,Fintech,\"20,000,000\"\nDelta,,US,Retail,100\n"
rules = F::Rules.new(employees: F.parse_range('50-500'), countries: F.parse_list('US, CA'), industries: F.parse_list('Software,Fintech'), revenue_min: 1_000_000.0)
r = F.from_csv(csv, rules)
check 'Acme passes', r[0].pass
check 'Beta fails on size and revenue', !r[1].pass && r[1].reasons.size == 2
check 'Cobalt fails only on country', r[2].reasons == ['country DE not allowed']
check 'Delta lists missing and wrong fields', r[3].reasons.include?('employees missing') && r[3].reasons.include?('industry Retail not allowed')
check 'range 50- has no upper bound', F.parse_range('50-') == [50, nil]
check 'range -500 has no lower bound', F.parse_range('-500') == [nil, 500]
check 'bad range raises', (begin; F.parse_range('lots'); false; rescue ArgumentError; true; end)
check 'no rules passes everything', F.from_csv(csv, F::Rules.new).all?(&:pass)
check 'missing name column raises', (begin; F.from_csv("employees\n5\n", rules); false; rescue ArgumentError; true; end)
check 'case is ignored', F.check({ 'name' => 'x', 'country' => 'us' }, F::Rules.new(countries: ['us'])).pass
check 'render counts passes', F.render(r).end_with?("1 of 4 pass\n")
puts F.render(r)
exit $fail
