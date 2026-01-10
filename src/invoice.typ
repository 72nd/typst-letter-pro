#let epc-string(
  iban,
  bic,
  account_holder,
  message,
) = (
  "BCD", // Service Tag, is always BCD
  "001", // Version, 001 -> EWR and non EWR countries
  "1", // Characters set, 1 -> UTF-8
  "SCT", // Identification, SCT -> SEPA Credit Transfer
  bic, // BIC, required with version 001
  account_holder, // Owner name of the bank account
  iban.replace(" ", ""), // IBAN
  "", // Optional SEPA Purpose-Codes as defined in DTA
  "", // Optional ISO 11649 RF Creditor Reference
  message, // Message/comment of the transfer.
).join("\n")

#let epc-qr() = { }

#let payment-info = { }
