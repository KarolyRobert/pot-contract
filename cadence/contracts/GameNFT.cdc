import "NonFungibleToken"
import "MetadataViews"
import "GameContent"
import "GameToken"
import "FlowToken"
import "Meta"



access(all) contract GameNFT: NonFungibleToken {

    access(all) event EquipAvatar(avatarID:UInt64)
    access(all) event changeNFT(id:UInt64,prevChangeBlock:UInt64?,changeBlock:UInt64,changeEpoch:UInt64,kind:String,data:[String])

    access(all) entitlement Equip
    access(all) entitlement Protect

    access(all) var mintedCount:UInt64
    //access(all) var totalSupply:UInt64

    /// Standard Paths
    access(all) let CollectionStoragePath: StoragePath
    access(all) let CollectionPublicPath: PublicPath
  

    access(account) let minter: @Minter

    access(all) resource interface Protectable {
        access(all) var protected: Bool

        access(contract) fun setProtected(protected: Bool) {
            self.protected = protected
        }
    }

    access(all) resource interface INFT:NonFungibleToken.NFT {
        access(all) let id:UInt64
        access(all) let category:String
        access(all) let type:String
        access(all) var currentOwner:Address
        access(all) var changeBlock:UInt64
        access(all) var changeEpoch:UInt64

        access(all) view fun getData():{String:AnyStruct}
 
        access(all) view fun getViews(): [Type] {
            return [
                Type<MetadataViews.Display>(),
                Type<MetadataViews.Editions>(),
                Type<MetadataViews.NFTCollectionData>(),
                Type<MetadataViews.NFTCollectionDisplay>(),
                Type<MetadataViews.Serial>()
            ]
        }

        

        access(account) fun change(kind:String,data:[String]) {
            let prevChange = self.changeBlock
            self.changeBlock = getCurrentBlock().height
            self.changeEpoch = self.changeEpoch + 1
            emit changeNFT(id:self.id,prevChangeBlock:prevChange,changeBlock:self.changeBlock,changeEpoch:self.changeEpoch,kind:kind,data:data)
        }

        access(account) fun setOwner(owner:Address) {
            self.currentOwner = owner
            self.change(kind: "setOwner", data:[owner.toString()])
        }
       
        access(all) fun resolveView(_ view: Type): AnyStruct? {
            switch view {
                case Type<MetadataViews.Display>():
                    return MetadataViews.Display(
                        name: "RoGeR NFT",
                        description: "Something useful in Power of Truth game.",
                        thumbnail: MetadataViews.HTTPFile(
                            url: "https://pot.hobbyfork.com/images/\(self.category)/\(self.type).png"
                        )
                    )
                case Type<MetadataViews.Editions>():
                    // There is no max number of NFTs that can be minted from this contract
                    // so the max edition field value is set to nil
                    let editionInfo = MetadataViews.Edition(name: "Initial Edition", number: self.id, max: nil)
                    let editionList: [MetadataViews.Edition] = [editionInfo]
                    return MetadataViews.Editions(
                        editionList
                    )
                case Type<MetadataViews.Serial>():
                    return MetadataViews.Serial(
                        self.id
                    )
                case Type<MetadataViews.NFTCollectionData>():
                    return GameNFT.resolveContractView(resourceType: nil, viewType: Type<MetadataViews.NFTCollectionData>())
                case Type<MetadataViews.NFTCollectionDisplay>():
                    return GameNFT.resolveContractView(resourceType: nil, viewType: Type<MetadataViews.NFTCollectionDisplay>())
            }
            return nil
        }
    }

    access(all) resource BaseNFT: INFT{
        access(all) let id:UInt64
        access(all) let category:String
        access(all) let type:String
        access(all) var currentOwner:Address
        access(all) var changeBlock:UInt64
        access(all) var changeEpoch:UInt64

        access(all) view fun getData():{String:AnyStruct} {
            return {
                "id":self.id,
                "category":self.category,
                "type":self.type
            }
        }


        access(all) fun createEmptyCollection(): @{NonFungibleToken.Collection} {
            return <-GameNFT.createEmptyCollection(nftType: Type<@GameNFT.BaseNFT>())
        }


        init(category:String,type:String,owner:Address){

            post {
                GameNFT.mintedCount == before(GameNFT.mintedCount) + 1
                self.id == GameNFT.mintedCount
            }

            GameNFT.mintedCount = GameNFT.mintedCount + 1
           // GameNFT.totalSupply = GameNFT.totalSupply + 1
            self.id = GameNFT.mintedCount
            self.category = category
            self.type = type
            self.currentOwner = owner
            self.changeBlock = getCurrentBlock().height
            self.changeEpoch = 0
            self.change(kind: "mint", data:[category,type,owner.toString()])
        }

    }

    access(all) fun uintArrayToJSON(_ values: [UInt64]): String {
        var result = "["

        var i = 0
        while i < values.length {
            if i > 0 {
                result = "\(result),"
            }

            result = "\(result)\(values[i].toString())"
            i = i + 1
        }

        return "\(result)]"
    }

    access(all) fun stringArrayToJSON(_ values: [String]): String {
        var result = "["

        var i = 0
        while i < values.length {
            if i > 0 {
                result = "\(result),"
            }

            result = "\(result)\"\(values[i])\""
            i = i + 1
        }
        return "\(result)]"
    }


    access(all) resource PackNFT: INFT,Protectable {
        access(all) let id:UInt64
        access(all) let category:String
        access(all) let type:String
        access(all) var currentOwner:Address
        access(all) var changeBlock:UInt64
        access(all) var changeEpoch:UInt64
        access(all) var protected:Bool
        access(account) var packed: @{UInt64: {GameNFT.INFT}}

        access(all) view fun getData():{String:AnyStruct} {
            let result:{String:AnyStruct} = {
                "id":self.id,
                "category":self.category,
                "type":self.type
            }
            let keys = self.packed.keys
            let meta:{String:AnyStruct} = {}
            meta["size"] = keys.length
            switch(self.type){
                case "box":
                    break
                case "stack":
                    let nftType = (&self.packed[keys[0]] as &{GameNFT.INFT}?)!.getData()
                    let category = nftType["category"] as! String
                    let type = nftType["type"] as! String
                    meta["content"] = {"category":category,"type":type}
                    break
            }
            result["meta"] = meta
            return result
        }

        access(all) view fun getContent():{UInt64:{String:AnyStruct}} {
            let result:{UInt64:{String:AnyStruct}} = {}
            let ids = self.packed.keys
            for id in ids {
                result[id] = (&self.packed[id] as &{GameNFT.INFT}?)!.getData()
            }
            return result
        }

        access(account) fun unpack():@{UInt64: {GameNFT.INFT}} {
            let packed <- self.packed <- {}
            return <- packed 
        }

        access(all) fun createEmptyCollection(): @{NonFungibleToken.Collection} {
            return <-GameNFT.createEmptyCollection(nftType: Type<@GameNFT.PackNFT>())
        }

        init(category:String,type:String,owner:Address,packed:@{UInt64: {GameNFT.INFT}}){
            post {
                GameNFT.mintedCount == before(GameNFT.mintedCount) + 1
                self.id == GameNFT.mintedCount
            }
            GameNFT.mintedCount = GameNFT.mintedCount + 1
            //GameNFT.totalSupply = GameNFT.totalSupply + 1
            self.id = GameNFT.mintedCount
            self.category = category
            self.type = type
            self.currentOwner = owner
            self.packed <- packed
            self.changeBlock = getCurrentBlock().height
            self.changeEpoch = 0
            self.protected = false
            self.change(kind: "mint", data:[category,type,owner.toString(),GameNFT.uintArrayToJSON(self.packed.keys)])
        }
    }

    access(all) resource MetaNFT: INFT, Protectable {
        access(all) let id:UInt64
        access(all) let category:String
        access(all) let type:String
        access(all) let meta:Meta.MetaBuilder
        access(all) var changeBlock:UInt64
        access(all) var changeEpoch:UInt64
        access(all) var currentOwner:Address
        access(all) var protected:Bool


        access(all) view fun getData():{String:AnyStruct} {
            let meta = self.meta.build()
            let result:{String:AnyStruct} = {
                "id":self.id,
                "category":self.category,
                "type":self.type,
                "changeBlock":self.changeBlock,
                "changeEpoch":self.changeEpoch,
                "protected":self.protected
            }
            var resultMeta:{String:AnyStruct} = {}
            switch(self.category){
                case "item":
                    resultMeta["level"] = meta["level"]
                    resultMeta["needs"] = meta["needs"]
                    resultMeta["fate"] = meta["fate"]
                    resultMeta["ascendent"] = meta["ascendent"]
                    break
                case "spell":
                    resultMeta["level"] = meta["level"]
                    resultMeta["needs"] = meta["needs"]
                    resultMeta["fate"] = meta["fate"]
                    break
                case "avatar":
                    resultMeta["level"] = meta["level"]
                    resultMeta["class"] = meta["class"]
                    resultMeta["subClass"] = meta["subClass"]
                    resultMeta["ascendent"] = meta["ascendent"]
                    resultMeta["charm"] = meta["charm"]
                    resultMeta["skills"] = meta["skills"]
                    resultMeta["items"] = meta["items"]
                    resultMeta["spells"] = meta["spells"]
                    if let name = meta["name"] as? String {
                        resultMeta["name"] = name
                    }
                    break
                case "charm":
                    resultMeta["level"] = meta["level"]
                    resultMeta["type"] = meta["type"]
                    resultMeta["needs"] = meta["needs"]
                    resultMeta["ascendent"] = meta["ascendent"]
                    break
                case "chest": // "level":10,"wLevel":2,"event":"default","class":"elit"
                    resultMeta["level"] = meta["level"]
                    resultMeta["wLevel"] = meta["wLevel"]
                    resultMeta["event"] = meta["event"]
                    resultMeta["class"] = meta["class"]
                    resultMeta["ascendent"] = meta["ascendent"]
                    if let charm = meta["charm"] as? {String:AnyStruct} {
                        resultMeta["charm"] = charm
                    }
                    break
            }

            result["meta"] = resultMeta

            return result
        }
      
        access(all) view fun getMeta():{String:AnyStruct} {
            return self.meta.build()
        }

        access(all) fun createEmptyCollection(): @{NonFungibleToken.Collection} {
            return <-GameNFT.createEmptyCollection(nftType: Type<@GameNFT.MetaNFT>())
        }


        init(category:String,type:String,owner:Address,meta:{String:AnyStruct}){
            post {
                GameNFT.mintedCount == before(GameNFT.mintedCount) + 1
                self.id == GameNFT.mintedCount
            }
            GameNFT.mintedCount = GameNFT.mintedCount + 1
            //GameNFT.totalSupply = GameNFT.totalSupply + 1
            self.id = GameNFT.mintedCount
            self.category = category
            self.type = type
            self.currentOwner = owner
            self.meta = Meta.MetaBuilder(meta)
            self.changeBlock = getCurrentBlock().height
            self.changeEpoch = 0
            self.protected = false
           
            let data = [category,type,owner.toString()]
            switch category {
                case "avatar":
                    // specifikus adatok hozzáfűzése
                    let skills = (meta["skills"] as! [{String:AnyStruct}]).map(fun(skill:{String:AnyStruct}):String{
                        let type = skill["type"] as! String
                        return type
                    })
                    data.appendAll([
                        meta["class"] as! String,
                        meta["subClass"] as! String,
                        GameNFT.stringArrayToJSON(skills),
                        (meta["ascendent"] as! Int).toString()
                    ])
                    
                    break
                case "item":
                    let needs = meta["needs"] as! [String]
                    data.appendAll([
                        GameNFT.stringArrayToJSON(needs),
                        (meta["fate"] as! Int).toString(),
                        (meta["ascendent"] as! Int).toString()
                    ])
                   
                    break
                case "spell":
                    let needs = meta["needs"] as! [String]
                    data.appendAll([
                        GameNFT.stringArrayToJSON(needs),
                        (meta["fate"] as! Int).toString()
                    ])
                   
                    break
                case "chest":
                    data.appendAll([
                        (meta["level"] as! Int).toString(),
                        (meta["wLevel"] as! Int).toString(),
                        meta["event"] as! String,
                        meta["class"] as! String,
                        (meta["ascendent"] as! Int).toString()
                    ])
                    if let charm = meta["charm"] as? {String:AnyStruct} {
                        data.appendAll([
                            meta["category"] as! String,
                            meta["type"] as! String,
                            (charm["level"] as! Int).toString()
                        ])
                    }
                    break

            }
            self.change(kind: "mint", data: data)
        }
    }



    access(all) resource Collection: NonFungibleToken.Collection {
        access(all) var ownedNFTs: @{UInt64: {NonFungibleToken.NFT}}

        access(all) fun deposit(token: @{NonFungibleToken.NFT}) {
            if let ownerAddress = self.owner?.address {
                let nft <- token as! @{GameNFT.INFT}
                if ownerAddress != nft.currentOwner {
                    panic("alien nft not allow")
                }
                //nft.change(kind: "deposit", data:[ownerAddress.toString()])
                self.ownedNFTs[nft.id] <-! nft
            }else {
                panic("deposit not allowed to ownerless collection!")
            }
        }

        access(NonFungibleToken.Withdraw) fun withdraw(withdrawID: UInt64): @{NonFungibleToken.NFT} {
            let nft <- self.ownedNFTs.remove(key: withdrawID) ?? panic("NFT not found")
            return <- nft
        }

        access(all) view fun getIDs(): [UInt64] {
            return self.ownedNFTs.keys
        }

        access(all) view fun borrowNFT(_ id: UInt64): &{NonFungibleToken.NFT}? {
             return &self.ownedNFTs[id] // as &{NonFungibleToken.NFT}
        }

        access(NonFungibleToken.Withdraw) fun unpack(packID: UInt64) {
            let pack <- self.withdraw(withdrawID: packID) as! @GameNFT.PackNFT
            let content <- pack.unpack()
            let keys = content.keys
            while keys.length > 0 {
                let key = keys.removeFirst()
                let nft <- content.remove(key: key)!
                self.deposit(token: <- nft)
            }
            destroy content
            destroy pack
        }

        access(all) view fun getSupportedNFTTypes(): {Type: Bool} {
            return {
                Type<@GameNFT.BaseNFT>(): true,
                Type<@GameNFT.MetaNFT>(): true,
                Type<@GameNFT.PackNFT>(): true
            }
        }

        access(all) view fun isSupportedNFTType(type: Type): Bool {
            return type == Type<@GameNFT.BaseNFT>() || type == Type<@GameNFT.MetaNFT>() || type == Type<@GameNFT.PackNFT>()
        }

        access(all) fun createEmptyCollection(): @{NonFungibleToken.Collection} {
            return <-GameNFT.createEmptyCollection(nftType: Type<@GameNFT.BaseNFT>())
        }

        access(all) view fun getData():{UInt64:{String:AnyStruct}} {
            let keys = self.ownedNFTs.keys
            let result:{UInt64:{String:AnyStruct}} = {}
            for id in keys {
                result[id] = (&self.ownedNFTs[id] as &{NonFungibleToken.NFT}?) as! &{GameNFT.INFT}.getData()
            }
            return result
        }

        access(all) view fun getPackContent(_ id:UInt64):{UInt64:{String:AnyStruct}} {
            return ((&self.ownedNFTs[id] as &{NonFungibleToken.NFT}?) as! &GameNFT.PackNFT).getContent()
        }

        access(all) view fun getLoot(_ ids:[UInt64]):{UInt64:{String:AnyStruct}} {
            let result:{UInt64:{String:AnyStruct}} = {}
            for id in ids {
                result[id] = (&self.ownedNFTs[id] as &{NonFungibleToken.NFT}?) as! &{GameNFT.INFT}.getData()
            }
            return result
        }

        access(all) view fun getAvatar(avatarId:UInt64):{UInt64:{String:AnyStruct}} {
            let result:{UInt64:{String:AnyStruct}} = {}

            let avatarRef = (&self.ownedNFTs[avatarId] as &{NonFungibleToken.NFT}?) ?? panic("Avatar not found!")
            let avatar = avatarRef as! &GameNFT.MetaNFT
            let avatarData = avatar.getData()
            let avatarMeta = avatarData["meta"] as! {String:AnyStruct}
            let items = avatarMeta["items"] as! {String:UInt64}
            let spells = avatarMeta["spells"] as! {Int:UInt64}
            
            result[avatarData["id"] as! UInt64] = avatarData
            for class in items {
                let id = items[class]!
                if let itemRef = &self.ownedNFTs[id] as &{NonFungibleToken.NFT}? {
                    let item = itemRef as! &GameNFT.MetaNFT
                    let data = item.getData()
                    result[data["id"] as! UInt64] = data
                }
            }
            for index in spells {
                let id = spells[index]!
                if let spellRef = &self.ownedNFTs[id] as &{NonFungibleToken.NFT}? {
                    let spell = spellRef as! &GameNFT.MetaNFT
                    let data = spell.getData()
                    result[data["id"] as! UInt64] = data
                }
            }
            return result
        }

        access(all) view fun getGear(avatarId:UInt64):{UInt64:{String:AnyStruct}} {
            return self.getAvatar(avatarId: avatarId)
        }

        access(Equip) fun setAvatarEquipment(avatarId:UInt64,equipment:{String:AnyStruct}) {
            
            let consts = GameContent.getConsts()
            let zoneSize = consts["zoneSize"] as! &Int

            if let avatarRef = &self.ownedNFTs[avatarId] as &{NonFungibleToken.NFT}? {
                if let avatar = avatarRef as? &GameNFT.MetaNFT {
                    if avatar.category == "avatar" {
                        let currentMeta = avatar.meta.build()
                        let currentItems = currentMeta["items"] as! {String:UInt64}
                        let currentSpells = currentMeta["spells"] as! {Int:UInt64}
                        let newCharm = equipment["charm"] as! UInt64
                        let newItems = equipment["items"] as! {String:UInt64}
                        let newSpells = equipment["spells"] as! {Int:UInt64}
                        let level = currentMeta["level"] as! Int
                        let zone = level / *zoneSize
                       // let avatarClass = currentMeta["class"] as! String

                        if let charmRef = &self.ownedNFTs[newCharm] as &{NonFungibleToken.NFT}? {
                            if let talizman = charmRef as?  &GameNFT.MetaNFT {
                                if talizman.category == "charm" {
                                    currentMeta["charm"] = newCharm
                                }
                            }
                        }else{
                            currentMeta["charm"] = newCharm
                        }

                        for class in currentItems.keys {
                            if let iid = newItems[class] {
                                if let itemRef = &self.ownedNFTs[iid] as &{NonFungibleToken.NFT}? {
                                    if let item = itemRef as? &GameNFT.MetaNFT {
                                        if item.category == "item" {
                                            let itemMeta = item.meta.build()
                                            let itemClass = itemMeta["class"] as! String
                                           // let useFor = itemMeta["useFor"] as! [String]
                                            let itemZone = itemMeta["zone"] as! Int
                                            //if class == itemClass && itemZone <= zone && useFor.contains(avatarClass) {
                                            if class == itemClass && itemZone <= zone {
                                                currentItems[class] = iid
                                            }
                                        } 
                                    }
                                }else{
                                    currentItems[class] = iid
                                }
                            } 
                        }

                        let sids:{UInt64:Bool} = {}

                        for index in currentSpells.keys {
                            var set = false
                            let sid = newSpells[index]! 
                            if sids[sid] == true {
                                currentSpells[index] = 0
                            }else{
                                sids[sid] = true
                                if let spellRef =  &self.ownedNFTs[sid] as &{NonFungibleToken.NFT}? {
                                    if let spell = spellRef as? &GameNFT.MetaNFT {
                                        if spell.category == "spell" {
                                            currentSpells[index] = sid
                                            set = true
                                        }
                                    }
                                }else{
                                    currentSpells[index] = sid
                                    set = true
                                }
                                if !set {
                                    currentSpells[index] = 0
                                }
                            } 
                        }

                        currentMeta["items"] = currentItems
                        currentMeta["spells"] = currentSpells
                        avatar.meta.update(currentMeta)
                        emit EquipAvatar(avatarID:avatarId)
                    }
                }
            }
        }

        access(Protect) fun setProtection (nftId:UInt64,protected:Bool) {
            if let nftRef = &self.ownedNFTs[nftId] as &{NonFungibleToken.NFT}? {
                if let protectableNFTRef = nftRef as? &{GameNFT.Protectable} {
                    protectableNFTRef.setProtected(protected: protected)
                }
            }
        }

        init(){
            self.ownedNFTs <- {}
        }
    }

    access(all) resource Minter {

        /// Only the Minter can create NFTs
        access(all) fun mintBase(category:String,type:String,owner:Address): @{INFT} {//@GameNFT.BaseNFT {
            return <-create GameNFT.BaseNFT(category:category,type:type,owner:owner)
        }

        access(all) fun mintMeta(category:String,type:String,owner:Address,meta:{String:AnyStruct}): @{INFT} {   //@GameNFT.MetaNFT{NonFungibleToken.NFT} {
            return <-create GameNFT.MetaNFT(category:category,type:type,owner:owner,meta:meta)
        }

        access(all) fun mintPack(type:String,owner:Address,packed:@{UInt64: {GameNFT.INFT}}): @PackNFT {
            return <-create GameNFT.PackNFT(category:"pack",type:type,owner:owner,packed: <- packed)
        }
    }

    access(all) view fun getContractViews(resourceType: Type?): [Type] {
        return [
            Type<MetadataViews.Display>(),
            Type<MetadataViews.NFTCollectionData>(),
            Type<MetadataViews.NFTCollectionDisplay>()
        ]
    }

    access(all) fun resolveContractView(resourceType: Type?, viewType: Type): AnyStruct? {
        switch viewType {
            case Type<MetadataViews.NFTCollectionData>():
                let collectionData = MetadataViews.NFTCollectionData(
                    storagePath: self.CollectionStoragePath,
                    publicPath: self.CollectionPublicPath,
                    publicCollection: Type<&GameNFT.Collection>(),
                    publicLinkedType: Type<&GameNFT.Collection>(),
                    createEmptyCollectionFunction: (fun(): @{NonFungibleToken.Collection} {
                        return <-GameNFT.createEmptyCollection(nftType: Type<@GameNFT.BaseNFT>())
                    })
                )
                return collectionData
            case Type<MetadataViews.NFTCollectionDisplay>():
                let logo = MetadataViews.Media(
                    file: MetadataViews.HTTPFile(
                        url: "https://pot.hobbyfork.com/images/collection/logo.png"
                    ),
                    mediaType: "image/png"
                )
                let banner = MetadataViews.Media(
                    file: MetadataViews.HTTPFile(
                        url: "https://pot.hobbyfork.com/images/collection/banner.jpg"
                    ),
                    mediaType: "image/jpeg"
                )
                return MetadataViews.NFTCollectionDisplay(
                    name: "Power of Truth",
                    description: "This collection represents Power of Truth Collectibles.",
                    externalURL: MetadataViews.ExternalURL("https://pot.hobbyfork.com"),
                    squareImage: logo,
                    bannerImage: banner,
                    socials: {"twitter": MetadataViews.ExternalURL("https://x.com/pot_game_flow")}
                )
            case Type<MetadataViews.Display>():
                return MetadataViews.Display(
                    name: "Power of Truth",
                    description: "This collection represents Power of Truth Collectibles.",
                    thumbnail: MetadataViews.HTTPFile(
                        url: "https://pot.hobbyfork.com/images/collection/logo.png"
                    )
                )
        }
        return nil
    }

    access(all) fun createEmptyCollection(nftType: Type): @{NonFungibleToken.Collection} {
        return <- create Collection()
    }

    access(all) fun collect(loot:@[AnyResource],collection:&GameNFT.Collection?,fabatka:&GameToken.Fabatka?,flow:&FlowToken.Vault?){
        while loot.length > 0 {
            let res <- loot.removeFirst()
            if let base <- res as? @GameNFT.BaseNFT{
                collection!.deposit(token: <- base)
            }else if let meta <- res as? @GameNFT.MetaNFT{
                collection!.deposit(token: <- meta)
            }else if let pack <- res as? @GameNFT.PackNFT{
                collection!.deposit(token: <- pack)
            }else if let token <- res as? @GameToken.Fabatka {
                fabatka!.deposit(from:<-token)
            }else if let flowToken <- res as? @FlowToken.Vault {
                flow!.deposit(from: <- flowToken)
            }else{
                panic("Unexpected result!")
            }
        }
        destroy loot
    }

    init(){
        self.mintedCount = 0
        //self.totalSupply = 0
        self.CollectionStoragePath = StoragePath(identifier: "PotNFT_\(self.account.address.toString())")!
        self.CollectionPublicPath = PublicPath(identifier: "PotNFT_public_\(self.account.address.toString())")!
        self.minter <- create Minter()
    }
}