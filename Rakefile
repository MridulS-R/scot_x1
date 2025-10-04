require "bundler/gem_tasks"
require "fileutils"

task default: []

namespace :cleanup do
  desc "Prune old scot directories if empty (lib/scot/...)"
  task :prune_scot_dirs do
    roots = Dir.glob("lib/scot/**/") + ["lib/scot/"]
    removed = []
    roots.sort_by { |p| -p.count("/") }.each do |dir|
      next unless Dir.exist?(dir)
      if (Dir.children(dir) - %w[. ..]).empty?
        Dir.rmdir(dir)
        removed << dir
      end
    end
    puts removed.empty? ? "No empty scot directories to remove." : "Removed:\n- #{removed.join("\n- ")}"
  end
end
