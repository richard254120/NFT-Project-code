#[allow(duplicate_alias)]
module simple_nft::simple_nft {
    use std::string;
    use sui::package;
    use sui::display;
    use sui::object::UID;
    use sui::tx_context::TxContext;

    // One-Time Witness struct - must match module name in uppercase
    public struct SIMPLE_NFT has drop {}

    public struct SimpleNFT has key, store {
        id: UID,
        name: string::String,
        description: string::String,
        image_url: string::String,
    }

    // The OTW is automatically passed to init by the Sui runtime
    fun init(otw: SIMPLE_NFT, ctx: &mut TxContext) {
        // Claim the publisher object using the OTW
        let publisher = package::claim(otw, ctx);
        
        // Create a display object for the NFT
        let mut display = display::new<SimpleNFT>(&publisher, ctx);
        
        // Set up display fields
        display.add(
            string::utf8(b"name"),
            string::utf8(b"{name}")
        );
        display.add(
            string::utf8(b"description"),
            string::utf8(b"{description}")
        );
        display.add(
            string::utf8(b"image_url"),
            string::utf8(b"{image_url}")
        );
        
        // Update the display object
        display.update_version();
        
        // Transfer publisher and display to sender
        sui::transfer::public_transfer(publisher, sui::tx_context::sender(ctx));
        sui::transfer::public_transfer(display, sui::tx_context::sender(ctx));
    }

    // Mint a new NFT
    public entry fun mint_nft(
        name: vector<u8>,
        description: vector<u8>,
        image_url: vector<u8>,
        ctx: &mut TxContext
    ) {
        let nft = SimpleNFT {
            id: sui::object::new(ctx),
            name: string::utf8(name),
            description: string::utf8(description),
            image_url: string::utf8(image_url),
        };
        sui::transfer::public_transfer(nft, sui::tx_context::sender(ctx));
    }

    // Transfer NFT to another address
    public entry fun transfer_nft(
        nft: SimpleNFT,
        recipient: address,
    ) {
        
        sui::transfer::public_transfer(nft, recipient);
    }

    // Burn/delete an NFT
    public entry fun burn_nft(nft: SimpleNFT) {
        let SimpleNFT { id, name: _, description: _, image_url: _ } = nft;
        sui::object::delete(id);
    }
}