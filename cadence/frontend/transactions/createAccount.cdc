
transaction(publicKey: [UInt8]) {

    prepare(payer: auth(Storage, Capabilities) &Account) {

        let account: auth(Keys) &Account = Account(payer: payer)

        account.keys.add(
            publicKey: PublicKey(
                publicKey: publicKey,
                signatureAlgorithm: SignatureAlgorithm.ECDSA_P256
            ),
            hashAlgorithm: HashAlgorithm.SHA3_256,
            weight: 1000.0
        )
    }
}