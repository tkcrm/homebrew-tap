class Pgxgen < Formula
  desc "Generate Go models and CRUD SQL from PostgreSQL, MySQL and SQLite schemas"
  homepage "https://github.com/tkcrm/pgxgen"
  url "https://github.com/tkcrm/pgxgen/archive/refs/tags/v0.5.12.tar.gz"
  sha256 "153e2590a3dfbddd41b8aff3978418b76dc176dc82f50da0d0ff294be202b596"
  license "MIT"
  head "https://github.com/tkcrm/pgxgen.git", branch: "master"

  bottle do
    root_url "https://github.com/tkcrm/homebrew-tap/releases/download/pgxgen-0.5.12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "47aa1a10cce9bdf3c3bec5a5a16dceb1f8c846c94a302e40462eee1869e1c335"
    sha256 cellar: :any,                 x86_64_linux:  "d968f943dd557885e319049739d6309e9a2ca58041ff3aef138e673572bc6c79"
  end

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
