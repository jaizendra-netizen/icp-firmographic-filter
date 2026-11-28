# frozen_string_literal: true

require 'csv'

# Checks companies against firmographic rules you write down: headcount range, countries, industries, minimum revenue.
# Offline and deterministic; every failed row says which rule failed and why.
module IcpFirmographicFilter
  Rules = Struct.new(:employees, :countries, :industries, :revenue_min, keyword_init: true)
  Result = Struct.new(:name, :pass, :reasons, keyword_init: true)

  module_function

  # "50-500", "50-" (50 or more), "-500" (up to 500)
  def parse_range(text)
    lo, hi = text.to_s.split('-', 2).map(&:strip)
    raise ArgumentError, "bad range #{text.inspect}, use 50-500, 50- or -500" if hi.nil? && !text.to_s.include?('-')

    [lo.to_s.empty? ? nil : Integer(lo), hi.to_s.empty? ? nil : Integer(hi)]
  end

  def parse_list(text)
    text.to_s.split(',').map { |x| x.strip.downcase }.reject(&:empty?)
  end

  def number(value)
    s = value.to_s.strip.delete(',_ ')
    return nil if s.empty?

    Float(s)
  rescue ArgumentError
    nil
  end

  def check(row, rules)
    reasons = []
    if rules.employees
      lo, hi = rules.employees
      n = number(row['employees'])
      if n.nil? then reasons << 'employees missing'
      elsif lo && n < lo then reasons << "employees #{n.to_i} below #{lo}"
      elsif hi && n > hi then reasons << "employees #{n.to_i} above #{hi}"
      end
    end
    if rules.countries
      c = row['country'].to_s.strip.downcase
      if c.empty? then reasons << 'country missing'
      elsif !rules.countries.include?(c) then reasons << "country #{row['country'].to_s.strip} not allowed"
      end
    end
    if rules.industries
      i = row['industry'].to_s.strip.downcase
      if i.empty? then reasons << 'industry missing'
      elsif !rules.industries.include?(i) then reasons << "industry #{row['industry'].to_s.strip} not allowed"
      end
    end
    if rules.revenue_min
      r = number(row['revenue'])
      if r.nil? then reasons << 'revenue missing'
      elsif r < rules.revenue_min then reasons << "revenue #{r.to_i} below #{rules.revenue_min.to_i}"
      end
    end
    Result.new(name: row['name'].to_s, pass: reasons.empty?, reasons: reasons)
  end

  def from_csv(text, rules)
    table = CSV.parse(text, headers: true, header_converters: ->(h) { h.to_s.strip.downcase })
    raise ArgumentError, 'the CSV needs a name column' unless table.headers.include?('name')

    table.map { |row| check(row.to_h, rules) }
  end

  def render(results)
    out = +''
    results.each do |r|
      out << format("%-18s %s\n", r.name, r.pass ? 'PASS' : "FAIL  #{r.reasons.join('; ')}")
    end
    passed = results.count(&:pass)
    out << "#{passed} of #{results.size} pass\n"
    out
  end
end
