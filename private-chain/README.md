# Private MultiChain practical reference

This folder preserves the configuration work requested in Practice 3.

The supplied practice asks students to:
- Create a private MultiChain.
- Set a chain description.
- Enable `Anyone-can-connect`.
- Choose an initial block reward (the sample value here is `286730`).
- Set a minimum relay fee (sample value `130`).
- Connect peers, create assets and transfer assets.

`params.dat` is a reference note for those settings. MultiChain uses its own installed command-line tools and parameter syntax; follow the documentation for the version installed in your lab before using or changing the file. The Solidity marketplace in the main project runs on an EVM network and does not automatically create or connect to a MultiChain network.
