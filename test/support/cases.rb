# The cases the old and new code are run on.
module Cases
  MAIN = "<t><r:title/></t><r:content/>|<r:content part=\"sidebar\"/>"

  # share_layouts: the controller's variables, the view's content_for
  # blocks, the layout asked for, the page found at the path, the path.
  SHARED = [
    [{}, { "layout" => "<p>hi</p>" }, "Main", nil, "/account/login"],
    [{ "title" => "T" }, { "layout" => "x", "sidebar" => "s", "title" => "CT", "breadcrumbs" => "B" }, "Main", nil, "/a/b/"],
    [{}, { "layout" => "x", "title" => "CT", "breadcrumb" => "CB" }, "Missing", nil, "/"],
    [{ "title" => "", "breadcrumb" => "" }, { "title" => "CT" }, nil, nil, "/a"],
    [{ "breadcrumbs" => "IB" }, { "breadcrumbs" => "CB" }, "Main", nil, "/a"],
    [{}, { "layout" => "x" }, "Missing", { "rails" => true, "title" => "Area", "breadcrumb" => "Crumb", "layout" => "Other", "parts" => { "body" => "old", "extra" => "e" } }, "/area/x"],
    [{ "title" => "T" }, { "layout" => "x" }, "Main", { "rails" => true, "title" => "Area", "breadcrumb" => nil, "layout" => "Other" }, "/area"],
    [{}, { "layout" => "x" }, "Main", { "rails" => false, "title" => "Plain", "breadcrumb" => "P", "layout" => "Other" }, "/plain"],
    [{}, { "layout" => "x" }, "Main", "raise", "/nowhere"],
    [{ "title" => nil }, {}, nil, { "rails" => true, "title" => nil, "breadcrumb" => nil }, "/x"]
  ].freeze

  SHARED_LAYOUTS = { "Main" => MAIN, "Other" => "other <r:content/>" }.freeze

  # nested_layouts: the layouts, the page's layout and its body.
  NESTED_LAYOUTS = {
    "master" => "<html><r:body class=\"x\"><r:content_for_layout/></r:body>[<r:layout/>]</html>",
    "plain" => "<r:body><r:content_for_layout/></r:body>",
    "one" => "<r:inside_layout name=\" master \"><div><r:content_for_layout/></div><r:if_layout name=\"^on\">is one</r:if_layout><r:unless_layout name=\"master\">not master</r:unless_layout>{<r:layout/>}</r:inside_layout>",
    "inner" => "<r:inside_layout name=\"one\"><i><r:content_for_layout/></i><r:layout/></r:inside_layout>",
    "test" => "<r:if_layout name=\"(te|xx)\">y</r:if_layout><r:unless_layout name=\"te\">n</r:unless_layout><r:layout/>",
    "lost" => "<r:inside_layout name=\"nope\">x</r:inside_layout>",
    "unnamed" => "<r:inside_layout>x</r:inside_layout>",
    "nameless_if" => "<r:if_layout>x</r:if_layout>",
    "nameless_unless" => "<r:unless_layout>x</r:unless_layout>",
    "bodyless" => "<r:content_for_layout/>"
  }.freeze

  NESTED = [
    ["one", "BODY"], ["master", "BODY"], ["plain", "BODY"], ["inner", "BODY"], ["test", nil], ["lost", "B"],
    ["unnamed", "B"], ["nameless_if", "B"], ["nameless_unless", "B"], ["bodyless", nil], ["bodyless", "<r:layout/>"],
    [nil, "<r:layout/>|<r:body>b</r:body>"]
  ].freeze
end
