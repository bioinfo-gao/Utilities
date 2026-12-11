# Source: James Ban e-mail 2020-01-24 'stacked chart' (Gmail id 17e2e36b83a61d62), body code copied verbatim. Requires metagenomeSeq, phyloseq, ggplot2, RColorBrewer, reshape2.
# barchart showing composition comparison
alpha_div_barchart = function(ms_obs_data, tax_lvl = c("Phylum", "Family", "Genus"), filter_ra = 0.01, id.names = c("sampleID", "type"),
                              outdir, outfile=paste0("diversity_", tax_lvl, ".pdf"), width=20, col_set = c("Paired", "Set3")){
  tax_lvl = tax_lvl[1]

  if(class(ms_obs_data)=="phyloseq"){
    otu = as.matrix(data.frame(t(otu_table(ms_obs_data)),check.names = F))
    rownames(otu) = rownames(t(otu_table(ms_obs_data)))
    ms_obs_data = newMRexperiment(otu, phenoData=AnnotatedDataFrame(sample_data(ms_obs_data)),
                               featureData=AnnotatedDataFrame(data.frame(tax_table(ms_obs_data), check.names = F)))
  }

  subgroups = levels(factor(pData(ms_obs_data)[, id.names[2]]))
  count_by_tax = data.frame(aggTax(ms_obs_data, lvl = tax_lvl, out = "matrix"), check.names = F)
  count_by_tax = count_by_tax[rownames(count_by_tax)!="no_match", ]
  rownames(count_by_tax) = gsub(".__", "", rownames(count_by_tax))
  count_by_tax = data.frame(apply(count_by_tax, 2, function(h){h/sum(h)}), check.names = F)
  filter_tax = apply(count_by_tax, 1, function(h){any(h>filter_ra)})
  count_by_tax = count_by_tax[filter_tax,]
  count_by_tax[, tax_lvl] = rownames(count_by_tax)
  # print(head(count_by_tax))

  gp_tmpdat = reshape2::melt(count_by_tax, id.vars = tax_lvl)
  gp_tmpdat = merge(gp_tmpdat, pData(ms_obs_data)[, id.names], by.x="variable", by.y=id.names[1], all.x=T)
  #print(gp_tmpdat)
  colnames(gp_tmpdat)[2] = "taxon"
  tax_colors <- rev(colorRampPalette(brewer.pal(min(c(12, nrow(count_by_tax))), col_set[1]))(256))[ceiling(seq(length.out=nrow(count_by_tax),from=1,to=256))]
  names(tax_colors) = levels(factor(gp_tmpdat[, "taxon"]))
  gp_tmpdat$type = gp_tmpdat[, id.names[2]]
  gp_tmpdat.sub = gp_tmpdat[gp_tmpdat$type %in% subgroups, ]
  gp_tmpdat.sub$type = factor(gp_tmpdat.sub$type, levels = subgroups)
  # print(gp_tmpdat.sub)

  # Plot
  require(scales)
  gg_1 = ggplot(gp_tmpdat.sub, aes(x = variable, y = value, fill = taxon)) +
    facet_grid(.~type, scales = "free_x", space = "free") +
    geom_bar(stat = "identity") +
    scale_fill_manual("", values = tax_colors) +
    scale_y_continuous(labels = percent, expand = c(0,0)) +
    # Remove x axis title
    theme_bw() +
    theme(axis.title.x = element_blank(),
          axis.ticks.x = element_blank(),
          axis.text.x = element_blank(),
          axis.text.y = element_text(colour="black",size=14),
          axis.title.y = element_text(colour="black",size=14),
          strip.text.x = element_text(size = 14, colour = "black"),
          strip.background = element_blank(),
          legend.text=element_text(size=14)) +
    #
    guides(fill = guide_legend(reverse = FALSE, keywidth = 1, keyheight = 1)) +
    ylab(paste0("Relative Abundance (>",scales::percent(filter_ra), ")\n")) +
    ggtitle(paste(tax_lvl, "Composition by Treatments"))
  ggsave(file.path(outdir, outfile),
         gg_1,
         device = "pdf",
         width = 8*ncol(ms_obs_data)/width,
         height = 4.25)

  #count_by_tax
}
