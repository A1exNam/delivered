// Run at the repository root with Node and sharp. A pattern limits the
// output. The full render replaces all drawings, including custom copies.
require("./bay.cjs")
require("./street.cjs")
require("./neighbors.cjs")
require("./kit.cjs")
require("./courier.cjs")
require("./cargo.cjs")
require("./platforms.cjs")
require("./scenery.cjs")
require("./draw.cjs").finish()
