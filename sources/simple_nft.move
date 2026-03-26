module simple_nft::secure_nft {

    use std::string::{Self, String};
    use sui::package;
    use sui::display;
    use sui::event;

    /// One-Time Witness
    public struct SECURE_NFT has drop {}

    /// NFT Object
    public struct NFT has key, store {
        id: UID,
        name: String,
        description: String,
        image_url: String,
    }

    /// Admin Capability
    public struct AdminCap has key, store {
        id: UID
    }

    /// Supply Control
    public struct Supply has key, store {
        id: UID,
        count: u64,
        max: u64
    }

    /// Mint Event
    public struct MintEvent has copy, drop {
        minter: address,
        name: String
    }

    /// INIT
    fun init(otw: SECURE_NFT, ctx: &mut TxContext) {

        let publisher = package::claim(otw, ctx);

        let mut disp = display::new<NFT>(&publisher, ctx);

        disp.add(string::utf8(b"name"), string::utf8(b"{name}"));
        disp.add(string::utf8(b"description"), string::utf8(b"{description}"));
        disp.add(string::utf8(b"image_url"), string::utf8(b"{image_url}"));

        disp.update_version();

        let admin = AdminCap { id: object::new(ctx) };

        let supply = Supply {
            id: object::new(ctx),
            count: 0,
            max: 100
        };

        let sender = tx_context::sender(ctx);

        transfer::public_transfer(publisher, sender);
        transfer::public_transfer(disp, sender);
        transfer::public_transfer(admin, sender);
        transfer::public_transfer(supply, sender);
    }

    /// 🔐 MINT (BEST PRACTICE VERSION)
    public fun mint_nft(
        admin: &AdminCap,
        supply: &mut Supply,
        name: vector<u8>,
        description: vector<u8>,
        image_url: vector<u8>,
        ctx: &mut TxContext
    ): NFT {

        let _ = admin;

        assert!(supply.count < supply.max, 0);

        assert!(vector::length(&name) > 0, 1);
        assert!(vector::length(&description) > 0, 2);
        assert!(vector::length(&image_url) > 0, 3);

        let nft = NFT {
            id: object::new(ctx),
            name: string::utf8(name),
            description: string::utf8(description),
            image_url: string::utf8(image_url),
        };

        supply.count = supply.count + 1;

        let sender = tx_context::sender(ctx);

        event::emit(MintEvent {
            minter: sender,
            name: nft.name
        });

        // ✅ RETURN instead of transfer
        nft
    }

    /// Transfer (caller decides)
    public fun transfer_nft(nft: NFT, recipient: address) {
        transfer::public_transfer(nft, recipient);
    }

    /// Burn
    public fun burn_nft(nft: NFT) {
        let NFT { id, name: _, description: _, image_url: _ } = nft;
        object::delete(id);
    }
}
