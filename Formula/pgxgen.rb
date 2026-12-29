class Pgxgen < Formula
  desc "Generate Go models and CRUD SQL from PostgreSQL, MySQL and SQLite schemas"
  homepage "https://github.com/tkcrm/pgxgen"
  url "https://github.com/tkcrm/pgxgen/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "d1a4bb08b52f1d290495d742d7d45a2038eba81434bd660622dad8d97aefb9b9"
  license "MIT"
  head "https://github.com/tkcrm/pgxgen.git", branch: "master"

  bottle do
    root_url "https://github.com/tkcrm/homebrew-tap/releases/download/pgxgen-0.6.1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d61893cb92400f04a70940d845808481905688eda6bc3e6892e32a6bfceb5a0d"
    sha256 cellar: :any,                 x86_64_linux:  "cefd2e30312b960ff7eb68e9fe4b2f8165ce7a16ab3010ee1c991dd564320fa3"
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
