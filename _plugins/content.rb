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

class ProjectPages < Jekyll::Generator
  def generate(site)
    keys = site.data["timeline"].map { |row| row["project"] }
    keys.concat(site.collections.fetch("explorations").docs.map { |doc| doc.data["project"] if doc.write? })
    keys.compact.uniq.each do |key|
      raise "Invalid project key #{key.inspect}" unless key.to_s.match?(/\A[a-zA-Z0-9_-]+\z/)
      project = site.data.fetch("projects", {})[key] || {}
      page = Jekyll::PageWithoutAFile.new(site, site.source, "projects/#{key}", "index.html")
      page.data.merge!("layout" => "project", "project" => key,
                       "title" => project["name"] || key, "description" => project["description"])
      site.pages << page
    end
  end
end
