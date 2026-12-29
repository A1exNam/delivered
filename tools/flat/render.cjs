// Run at the repository root with Node and sharp. A pattern limits the
// output. The full render replaces all drawings, including custom copies.
// Use --check to compare the checked-in illustrations without writing.
require("./bay.cjs")
require("./street.cjs")
require("./interiors.cjs")
require("./murals.cjs")
require("./neighbors.cjs")
require("./kit.cjs")
require("./courier.cjs")
require("./fleet.cjs")
require("./garage.cjs")
require("./cargo.cjs")
require("./platforms.cjs")
require("./venues.cjs")
require("./scenery.cjs")
require("./interface.cjs")
require("./travel/atlas.cjs")
require("./draw.cjs").finish()
