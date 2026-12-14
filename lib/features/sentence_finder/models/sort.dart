enum Sort {
  relevance("relevance"),
  asc_words("words"),
  desc_words("-words"),
  asc_created("created"),
  desc_created("-created"),
  modified("modified"),
  random("random");

  final String s;

  const Sort(this.s);
}
