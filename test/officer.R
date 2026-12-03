pptx <- officer::read_pptx(file.path("templates", "template figurenboek oko.pptx"))

officer::pptx_summary(pptx)

officer::layout_summary(pptx)

officer::layout_properties(pptx)

officer::layout_default(pptx)

officer::slide_summary(pptx)

officer::doc_properties(pptx)

pptx$slide$length()