class Pgxgen < Formula
  desc "Generate Go models and CRUD SQL from PostgreSQL, MySQL and SQLite schemas"
  homepage "https://github.com/tkcrm/pgxgen"
  url "https://github.com/tkcrm/pgxgen/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "4c0c5d8e6eacbecd374af37742cb157051da4ed60f0de3b9a2f9c982f203f13e"
  license "MIT"
  head "https://github.com/tkcrm/pgxgen.git", branch: "master"

  bottle do
    root_url "https://github.com/tkcrm/homebrew-tap/releases/download/pgxgen-0.5.11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "80cee697d3d1a3660c4d8a0f85be6606dce0619e7cbdd5f1865547310931d0af"
    sha256 cellar: :any,                 x86_64_linux: "5f7dce587911bbd7d84bec1a288176d403bd6bc354ac975d208d929809bba776"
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
