## Vector DB Use Case

Imagine a lawyer searching a 500-page merger agreement for clauses about
what happens if one party defaults. She types "consequences of default"
into a keyword search tool. The system returns nothing — because the
contract uses the phrase "events of breach and resulting obligations"
throughout. Same meaning, different words. The lawyer misses critical
information.

This is the core failure of keyword-based search in legal contexts.
Contracts are written by lawyers, for lawyers — full of formal synonyms,
Latin phrases, and domain-specific language that varies across firms,
jurisdictions, and decades. A keyword system is completely blind to this
variation. It matches strings, not meaning.

A vector database approaches the problem differently. Before any search
happens, the contract is broken into chunks — paragraphs or sections —
and each chunk is converted into a numerical vector using an embedding
model. This vector captures the semantic meaning of the text, not just
its words. When the lawyer asks "What happens if a party defaults?", that
question is also converted into a vector. The database then finds chunks
whose vectors are mathematically closest to the query vector — these are
the most semantically similar passages, regardless of exact wording.

In our own experiment, the query "The bowler took three wickets in one
over" correctly retrieved cricket sentences even though none of them
shared more than one or two words with the query. The same principle
applies to legal search — "consequences of default" would surface "events
of breach and resulting obligations" because their meanings are close in
the embedding space.

For a law firm handling hundreds of contracts, this is not a convenience
— it is the difference between finding the right clause and missing it
entirely.