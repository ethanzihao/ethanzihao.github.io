Jekyll::Hooks.register :site, :post_read do |site|
  rows = site.data.fetch("updates", {}).values.flatten
  ids = {}
  rows.each do |row|
    id = row.fetch("id")
    raise "Invalid or duplicate update #{id}" unless id =~ /\A[a-z0-9-]+\z/ && !ids[id]
    ids[id] = true
    row["date"] = Date.iso8601(row.fetch("date").to_s).iso8601
  end
  site.data["timeline"] = rows.sort_by { |r| [r["date"], r.fetch("order",0), r["id"]] }.reverse
end
