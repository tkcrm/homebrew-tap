class Pgxgen < Formula
  desc "Generate Go models and CRUD SQL from PostgreSQL, MySQL and SQLite schemas"
  homepage "https://github.com/tkcrm/pgxgen"
  url "https://github.com/tkcrm/pgxgen/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "4c0c5d8e6eacbecd374af37742cb157051da4ed60f0de3b9a2f9c982f203f13e"
  license "MIT"
  head "https://github.com/tkcrm/pgxgen.git", branch: "master"

  depends_on "go" => :build

  def install
    # pg_query_go wraps the C libpg_query, so the build needs cgo.
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=v#{version}"), "./cmd/pgxgen"
  end

  test do
    assert_match "pgxgen version v#{version}", shell_output("#{bin}/pgxgen version")

    # Parses a real schema, which exercises the cgo PostgreSQL parser.
    (testpath/"migrations/001_init.up.sql").write <<~SQL
      CREATE TABLE users (
        id uuid PRIMARY KEY,
        email text NOT NULL
      );
    SQL
    (testpath/"pgxgen.yaml").write <<~YAML
      version: "2"
      schemas:
        - name: main
          engine: postgresql
          schema_dir: migrations
          tables:
            users:
              primary_column: id
    YAML
    assert_match "config is valid", shell_output("#{bin}/pgxgen --config pgxgen.yaml validate 2>&1")
  end
end
