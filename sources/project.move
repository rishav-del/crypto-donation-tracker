module CryptoDonation::DonationTracker {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Struct to track total donations received by an address.
    struct Donation has key {
        total_received: u64,
    }

    /// Initialize donation tracking for the signer.
    /// Must be called once by the recipient to start tracking donations.
    public fun init_tracker(recipient: &signer) {
        let address = signer::address_of(recipient);
        // Create Donation resource with 0 total received
        let donation = Donation { total_received: 0 };
        move_to(recipient, donation);
    }

    /// Donate AptosCoin tokens to a recipient's donation tracker.
    /// Transfers the amount from the donor to the recipient and updates total_received.
    public fun donate(donor: &signer, recipient_addr: address, amount: u64) acquires Donation {
        // Withdraw coins from donor
        let coins = coin::withdraw<AptosCoin>(donor, amount);
        // Deposit coins to recipient
        coin::deposit<AptosCoin>(recipient_addr, coins);

        // Update recipient's total_received
        let donation_ref = borrow_global_mut<Donation>(recipient_addr);
        donation_ref.total_received = donation_ref.total_received + amount;
    }
}
