require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

task default: %i[spec]

desc "Bump the gem version and move the Unreleased changelog entries under it"
task :prepare_release, [:version] do |_, args|
  version = args[:version].to_s.strip.delete_prefix("v")
  abort("usage: rake 'prepare_release[X.Y.Z]'") unless Gem::Version.correct?(version) && !version.empty?

  version_file = "lib/livekit/version.rb"
  current = File.read(version_file)[/VERSION = "([^"]+)"/, 1]
  if Gem::Version.new(version) <= Gem::Version.new(current)
    abort("#{version} is not newer than the current version #{current}")
  end

  changelog = File.read("CHANGELOG.md")
  unreleased = changelog[/^## \[Unreleased\]\n(.*?)(?=^## \[)/m, 1]
  abort("CHANGELOG.md has no ## [Unreleased] section") if unreleased.nil?
  abort("CHANGELOG.md has no entries under ## [Unreleased]") if unreleased.strip.empty?

  replace = lambda do |path, from, to|
    text = File.read(path)
    abort("#{path}: #{from.inspect} not found") unless text.include?(from)
    File.write(path, text.sub(from, to))
  end
  replace.call(version_file, %(VERSION = "#{current}"), %(VERSION = "#{version}"))
  # The gem is a path dependency of its own bundle, so the lockfile records its
  # version too; a stale entry fails `bundle install` in frozen mode.
  replace.call("Gemfile.lock", "livekit-server-sdk (#{current})", "livekit-server-sdk (#{version})")
  replace.call("CHANGELOG.md", "## [Unreleased]\n", "## [Unreleased]\n\n## [#{version}]\n")

  puts "Prepared #{version} (was #{current})"
end

desc "Generate protobuf stubs"
task :proto do
  ok = system("protoc",
         "--proto_path=protocol/protobufs",
         "--ruby_out=lib/livekit/proto",
         "--twirp_ruby_out=lib/livekit/proto",
         "-Iprotocol",
         "./protocol/protobufs/livekit_agent.proto",
         "./protocol/protobufs/livekit_agent_dispatch.proto",
         "./protocol/protobufs/livekit_egress.proto",
         "./protocol/protobufs/livekit_ingress.proto",
         "./protocol/protobufs/livekit_sip.proto",
         "./protocol/protobufs/livekit_metrics.proto",
         "./protocol/protobufs/livekit_models.proto",
         "./protocol/protobufs/livekit_room.proto",
         "./protocol/protobufs/livekit_rtc.proto",
         "./protocol/protobufs/livekit_webhook.proto",
         "./protocol/protobufs/livekit_connector.proto",
         "./protocol/protobufs/livekit_connector_twilio.proto",
         "./protocol/protobufs/livekit_connector_whatsapp.proto",
         "./protocol/protobufs/exposure/options.proto",
         "./protocol/protobufs/logger/options.proto")
  abort("protoc failed to generate protobuf stubs") unless ok
end
