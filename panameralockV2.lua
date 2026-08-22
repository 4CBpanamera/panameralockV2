-- ============================================
-- INVENTORY PLUS V2
-- ============================================

while not game:IsLoaded() do task.wait() end
if getgenv().InventoryPlus == "V2" then 
    for _, ui in ipairs(game.CoreGui:GetChildren()) do
        if ui.Name == "InventoryPlusV2" then 
            ui:Destroy()
        end
    end
    task.wait()
end
getgenv().InventoryPlus = "V2"

for _, folder in {
    "InventoryPlusV2",
    "InventoryPlusV2/Config",
    "InventoryPlusV2/Config/FavoritesSaves"
} do
    if not isfolder(folder) then makefolder(folder) end
end

for _, file in {
    "InventoryPlusV2/Config/FavoritesSaves/Favorites.json"
} do
    if not isfile(file) then writefile(file, "") end
end

local LocalPlayer = game.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 9e9)
local TabContents = PlayerGui:WaitForChild("MenuGui", 9e9):WaitForChild("Menu", 9e9):WaitForChild("TabContents", 9e9)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local MenuToys = ReplicatedStorage.MenuToys
local SpawnToyRemoteFunction, DestroyToy, BuyToyRemoteFunction = MenuToys.SpawnToyRemoteFunction, MenuToys.DestroyToy, MenuToys.BuyToyRemoteFunction
local SpawnedInToys = workspace[LocalPlayer.Name.."SpawnedInToys"]

local CoreGui = game.CoreGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InventoryPlusV2"
ScreenGui.Parent = game.CoreGui
ScreenGui.DisplayOrder = -1

local Inventory = {
    Toys = {
        AlreadyHave = {},
        Spawned = {},
        ToBuy = {},
        ToysTypes = {
            Furniture = {
                "ArmChairBlue", "BathroomShower", "BathroomSink", "BedBlanketBlue", "BedFramedOrange",
                "BedFuton", "ChildrensChair", "ChildrensCouch", "ChildrensDesk", "ChildrensShelf",
                "ChildrensTable", "ChildrensTableBench", "ChildrensTableBenchSmall", "ClockAlarm", "ComputerLaptopOld",
                "CouchBlue", "CounterCorner", "CounterSink", "CounterStraight", "FactoryBench",
                "FactoryCabinet", "FactoryChair", "FactoryCouch", "FactoryDesk", "FactoryDeskMini",
                "FactoryLight", "FactoryShelf", "FactoryTable", "FanElectricLittle", "FanPaper",
                "FridgeBlack", "FutureAngularDesk", "JapaneseBanner", "JapaneseBench", "JapaneseChair",
                "JapaneseCouch", "JapaneseDeskMini", "JapaneseDresser", "JapaneseLantern", "JapaneseShelf",
                "JapaneseTable", "JukeboxBlue", "JukeboxOrange", "LadderLightBrown", "LightLampGray",
                "MachineWasher", "NormalBench", "NormalCabinet", "NormalDesk", "NormalShelves",
                "OvenRusty", "PlantPottedBonsai", "PlantPottedCactus", "PlantPottedTree", "PlantPottedTreeChristmas",
                "RedGateGong", "SpookyBench", "SpookyCabinet", "SpookyChair", "SpookyCouch",
                "SpookyDesk", "SpookyShelf", "SpookyStool", "SpookyTable", "TableLunchTable",
                "TableSmallLabTable", "TableWoodFourLegsBrown", "TableWoodTwoLegs", "TelevisionFlatscreen", "TelevisionGray",
                "ToiletGold", "ToiletWhite", "ArmChairDarkGray", "ArmChairPink", "ArmChairWhite",
                "CouchDarkGray", "CouchPink", "CouchWhite", "OvenDarkGray", "OvenMicrowaveWhite"
            },
            Lights = {
                "BallMagicLight", "Campfire", "DiscoColorBall", "FactoryLight", "FireworkSparkler",
                "JapaneseLantern", "LightLampDeskLampBent", "LightLampGray", "MineralCrystalPink", "SpookyCandle1",
                "SpookyCandle3", "SpookyCandle5", "SpotlightBlue", "SpotlightWhite", "SpotlightGreen",
                "SpotlightRed"
            },
            Food = {
                "CupMugWhite", "FoodBanana", "FoodBread", "FoodBroccoli", "FoodCakePink",
                "FoodCoconut", "FoodDippyEgg", "FoodDonut", "FoodFrenchFries", "FoodHamburger",
                "FoodHotSauce", "FoodHotdog", "FoodMayonnaise", "FoodMeatStick", "FoodMushroomPoison",
                "FoodPizzaCheese", "FoodPizzaPepperoni", "FoodPlate", "FoodSodaCan", "PoopPile",
                "PoopPileSparkle", "CupMugBrown"
            },
            Props = {
                "AnvilGray", "BallBasketball", "BellBig", "BellSmall", "BookManyPages",
                "BookNormal", "BoxCrateWood", "DiceBig", "DiceSmall", "DrawerLightBrown",
                "FlagUnitedStatesOfAmerica", "FoodPlate", "GlassBoxGray", "HayBale", "MineralCrystalPink",
                "MineralDiamond", "MineralIngotGold", "PalletLightBrown", "PoopPile", "PoopPileSparkle",
                "RedGateGong", "RollerGrayPurple", "Snowflake", "TeapotUtah", "TetracubeI",
                "TetracubeJ", "TetracubeL", "TetracubeO", "TetracubeS", "TetracubeT",
                "TetracubeZ", "ToyAnimalBear", "ToyAnimalDuck", "ToyAnimalFrog", "ToyAnimalTiger",
                "ToyAnimalUnicorn", "YouFigurine"
            },
            Toys = {
                "Airhorn", "BallSnowball", "BombBalloon", "BombDarkMatter", "BombMissile",
                "Boombox", "BubbleBlower", "BucketPaint", "Campfire", "CreatureBlobman",
                "DiscoColorBall", "FireExtinguisher", "FireworkMissile", "FireworkSmokeBomb", "FireworkSparkler",
                "FloatingIsland", "FlyingToyHelicopter", "FlyingToyPlane", "FlyingToyUfo", "FoodHotSauce",
                "InstrumentBrassBugle", "InstrumentBrassTrumpet", "InstrumentBrassVuvuzela", "InstrumentDrumBongos", "InstrumentDrumSnare",
                "InstrumentGuitarAcoustic", "InstrumentGuitarBanjo", "InstrumentGuitarLyre", "InstrumentGuitarUkulele", "InstrumentGuitarViolin",
                "InstrumentPianoKeyboard", "InstrumentPianoMelodica", "InstrumentVoiceMicrophone", "InstrumentWoodwindOcarina", "InstrumentWoodwindSaxophone",
                "JukeboxBlue", "JukeboxOrange", "MidiMaker", "MusicKeyboard", "NinjaKatana",
                "NinjaKunai", "NinjaShuriken", "NpcRobloxianMascot", "PaperPlane", "PetSnowman",
                "PetTurkeyLeg", "PlayhouseGingerbread", "PresentBig", "PresentSmall", "SantaSleigh",
                "SoundWaveMaker", "ToiletGold", "ToiletWhite", "ToolCleaver", "ToolDiggingForkRusty",
                "ToolPencil", "ToolPickaxe", "TractorGreen", "TractorOrange", "TractorRed",
                "YouDecoy", "YouLittle", "SprayCanWD"
            },
            All = {
                "Airhorn", "AnvilGray", "ArmChairBlue", "BallBasketball", "BallMagicLight",
                "BallSnowball", "BathroomShower", "BathroomSink", "BedBlanketBlue", "BedFramedOrange",
                "BedFuton", "BellBig", "BellSmall", "BombBalloon", "BombDarkMatter",
                "BombMissile", "BookManyPages", "BookNormal", "Boombox", "BoxCrateWood",
                "BubbleBlower", "BucketPaint", "Campfire", "ChildrensChair", "ChildrensCouch",
                "ChildrensDesk", "ChildrensShelf", "ChildrensTable", "ChildrensTableBench", "ChildrensTableBenchSmall",
                "ClockAlarm", "ComputerLaptopOld", "CouchBlue", "CounterCorner", "CounterSink",
                "CounterStraight", "CreatureBlobman", "CupMugWhite", "DiceBig", "DiceSmall",
                "DiscoColorBall", "DrawerLightBrown", "FactoryBench", "FactoryCabinet", "FactoryChair",
                "FactoryCouch", "FactoryDesk", "FactoryDeskMini", "FactoryLight", "FactoryShelf",
                "FactoryTable", "FanElectricLittle", "FanPaper", "FireExtinguisher", "FireworkMissile",
                "FireworkSmokeBomb", "FireworkSparkler", "FlagUnitedStatesOfAmerica", "FloatingIsland", "FlyingToyHelicopter",
                "FlyingToyPlane", "FlyingToyUfo", "FoodBanana", "FoodBread", "FoodBroccoli",
                "FoodCakePink", "FoodCoconut", "FoodDippyEgg", "FoodDonut", "FoodFrenchFries",
                "FoodHamburger", "FoodHotSauce", "FoodHotdog", "FoodMayonnaise", "FoodMeatStick",
                "FoodMushroomPoison", "FoodPizzaCheese", "FoodPizzaPepperoni", "FoodPlate", "FoodSodaCan",
                "FridgeBlack", "FutureAngularDesk", "GlassBoxGray", "HayBale", "InstrumentBrassBugle",
                "InstrumentBrassTrumpet", "InstrumentBrassVuvuzela", "InstrumentDrumBongos", "InstrumentDrumSnare", "InstrumentGuitarAcoustic",
                "InstrumentGuitarBanjo", "InstrumentGuitarLyre", "InstrumentGuitarUkulele", "InstrumentGuitarViolin", "InstrumentPianoKeyboard",
                "InstrumentPianoMelodica", "InstrumentVoiceMicrophone", "InstrumentWoodwindOcarina", "InstrumentWoodwindSaxophone", "JapaneseBanner",
                "JapaneseBench", "JapaneseChair", "JapaneseCouch", "JapaneseDeskMini", "JapaneseDresser",
                "JapaneseLantern", "JapaneseShelf", "JapaneseTable", "JukeboxBlue", "JukeboxOrange",
                "LadderLightBrown", "LightLampDeskLampBent", "LightLampGray", "MachineWasher", "MidiMaker",
                "MineralCrystalPink", "MineralDiamond", "MineralIngotGold", "MusicKeyboard", "NinjaKatana",
                "NinjaKunai", "NinjaShuriken", "NormalBench", "NormalCabinet", "NormalDesk",
                "NormalShelves", "NpcRobloxianMascot", "OvenRusty", "PalletLightBrown", "PaperPlane",
                "PetSnowman", "PetTurkeyLeg", "PlantPottedBonsai", "PlantPottedCactus", "PlantPottedTree",
                "PlantPottedTreeChristmas", "PlayhouseGingerbread", "PoopPile", "PoopPileSparkle", "PresentBig",
                "PresentSmall", "RedGateGong", "RollerGrayPurple", "SantaSleigh", "Snowflake",
                "SoundWaveMaker", "SpookyBench", "SpookyCabinet", "SpookyCandle1", "SpookyCandle3",
                "SpookyCandle5", "SpookyChair", "SpookyCouch", "SpookyDesk", "SpookyShelf",
                "SpookyStool", "SpookyTable", "SpotlightBlue", "SpotlightWhite", "TableLunchTable",
                "TableSmallLabTable", "TableWoodFourLegsBrown", "TableWoodTwoLegs", "TeapotUtah", "TelevisionFlatscreen",
                "TelevisionGray", "TetracubeI", "TetracubeJ", "TetracubeL", "TetracubeO",
                "TetracubeS", "TetracubeT", "TetracubeZ", "ToiletGold", "ToiletWhite",
                "ToolCleaver", "ToolDiggingForkRusty", "ToolPencil", "ToolPickaxe", "ToyAnimalBear",
                "ToyAnimalDuck", "ToyAnimalFrog", "ToyAnimalTiger", "ToyAnimalUnicorn", "TractorGreen",
                "TractorOrange", "TractorRed", "YouDecoy", "YouFigurine", "YouLittle",
                "ArmChairDarkGray", "ArmChairPink", "ArmChairWhite", "CouchDarkGray", "CouchPink",
                "CouchWhite", "CupMugBrown", "OvenDarkGray", "OvenMicrowaveWhite", "SpotlightGreen",
                "SpotlightRed", "SprayCanWD"
            }
        },
        RealToys = {},
        FavoriteToys = {}
    },
    Connections = {},
    Tabs = {},
    InvisibleFrames = {},
    CurrentTab = "Your Toys",
    CurrentSubTab = "All",
    CurrentShopToy = "",
    LayoutOrderToys = -1,
    SelectingFavorites = false
}

for i, toy in TabContents.Toys.Contents:GetChildren() do
    if toy.Name == "UIGridLayout" then continue end
    Inventory.Toys.AlreadyHave[toy.Name] = {
        Name = toy.Name,
        Icon = toy.ViewItemButton.LowResImage.Image,
        RectOffset = toy.ViewItemButton.LowResImage.ImageRectOffset,
        IsDecoy = (toy.Name == "YouDecoy" or toy.Name == "YouFigurine" or toy.Name == "YouLittle") and true or false,
        RealToy = toy,
        Order = toy.LayoutOrder
    } 
end

for i, toy in TabContents.ToyShop.Contents:GetChildren() do
    if toy.Name == "UIGridLayout" then continue end
    Inventory.Toys.ToBuy[i] = {
        Name = toy.Name,
        Icon = toy.ViewItemButton.LowResImage.Image,
        IconColor = toy.ViewItemButton.LowResImage.ImageColor3,
        RectOffset = toy.ViewItemButton.LowResImage.ImageRectOffset,
        IsDecoy = (toy.Name == "YouDecoy" or toy.Name == "YouFigurine" or toy.Name == "YouLittle") and true or false,
        RealToy = toy,
        ToyDescription = toy.Parent.Parent.ToyInfoFrameHolder[toy.Name].ItemDesc.Text
    }
end

for i, toy in TabContents.ToyDestroy.Contents:GetChildren() do
    if toy.Name == "UIGridLayout" then continue end
    Inventory.Toys.Spawned[i] = {
        Name = toy.Name,
        Icon = toy.ViewItemButton.LowResImage.Image,
        IconColor = toy.ViewItemButton.LowResImage.ImageColor3,
        RectOffset = toy.ViewItemButton.LowResImage.ImageRectOffset,
        IsDecoy = (toy.Name == "YouDecoy" or toy.Name == "YouFigurine" or toy.Name == "YouLittle") and true or false,
        RealToy = toy,
        LayoutOrder = toy.LayoutOrder
    }
end

do
    local Data = readfile("InventoryPlusV2/Config/FavoritesSaves/Favorites.json")
    if Data ~= "" then
        Inventory.FavoriteToysNames = HttpService:JSONDecode(Data)
        for i, toy in Inventory.FavoriteToysNames do
            local RealToy = Inventory.Toys.AlreadyHave[toy.Name]
            if RealToy == nil then continue end
            Inventory.Toys.FavoriteToys[RealToy.Order] = toy.Name
        end
    end
end

local function AddConnection(Connection, Function, Name)
    local Conn = Connection:Connect(Function)
    Inventory.Connections[Name ~= nil and Name or #Inventory.Connections+1] = Conn
    return Conn
end

local function RemoveConnection(Connection)
    if Inventory.Connections[Connection] ~= nil then
        Inventory.Connections[Connection]:Disconnect()
        Inventory.Connections[Connection] = nil
    end
end

local function CreateElement(Name, Props)
    local Element = Instance.new(Name)
    for i, v in Props or {} do Element[i] = v end
    return Element
end

local function SetChildren(Parent, Children)
    for i, v in Children do v.Parent = Parent end
    return Parent
end

local function PlaySound(Name)
    PlayerGui.MenuGui[Name]:Play()
end

local function PlayTween(...)
    local ArgsFunction = {...}
    local Parent, Info, Args = table.unpack(ArgsFunction)
    Info = TweenInfo.new(typeof(Info) == "table" and table.unpack(Info) or Info)
    TweenService:Create(Parent, Info, Args):Play()
end

local function CreateMainWindow()
    local IsVisible = true
    local MainWindow = SetChildren(CreateElement("Frame", {
        Transparency = 0.3,
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        Size = UDim2.new(0, 850, 0, 550),
        Position = UDim2.new(0.5, -425, 0.5, -300),
        Parent = ScreenGui,
        Name = "MainWindow",
        Visible = false,
        ClipsDescendants = true
    }), {
        CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
        CreateElement("UIStroke", {
            Color = Color3.fromRGB(20, 20, 20),
            Thickness = 2,
            Transparency = 0.42
        }),
        SetChildren(CreateElement("Frame", {
            Transparency = 1,
            Size = UDim2.new(1, 0, 0, 60),
            Parent = ScreenGui,
            Name = "TopBar"
        }), {
            CreateElement("TextLabel", {
                Text = "Your Toys",
                Font = Enum.Font.GothamBlack,
                TextColor3 = Color3.fromRGB(240, 240, 240),
                RichText = true,
                BackgroundTransparency = 1,
                TextSize = 26,
                Position = UDim2.new(0.5, 0, 0, 25),
                Name = "TabName",
                ZIndex = 2
            }),
            CreateElement("ImageButton", {
                Size = UDim2.new(0, 25, 0, 25),
                Position = UDim2.new(1, -40, 0, 12),
                BackgroundTransparency = 1,
                Name = "CloseButton",
                Image = "rbxassetid://7072725342"
            }),
            CreateElement("Frame", {
                BackgroundColor3 = Color3.fromRGB(20, 20, 20),
                Transparency = 0.7,
                Size = UDim2.new(1, -70, 0, 0.5),
                Position = UDim2.new(0, 70, 0, 51),
                Name = "Stroke"
            }),
        })
    })

    local TabHolder = SetChildren(CreateElement("Frame", {
        Parent = MainWindow,
        Name = "TabHolder",
        Transparency = 1,
        Size = UDim2.new(0, 68, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        ZIndex = 10
    }), {
        CreateElement("Frame", {
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
            Transparency = 0.7,
            Size = UDim2.new(0, 0.5, 1, 0),
            Position = UDim2.new(0, 68, 0, 0),   
            Name = "Stroke"
        })
    })

    local ItemContainer = SetChildren(CreateElement("Frame", {
        BackgroundTransparency = 1,
        Name = "Container",
        Parent = MainWindow,
        Position = UDim2.new(0, 71, 0, 100),
        Size = UDim2.new(1, -70, 1, -160),
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
    }), {
        CreateElement("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 100)
        })
    })

    local InventoryBar = SetChildren(CreateElement("Frame", {
        Parent = MainWindow,
        Name = "InventorySpace",
        Size = UDim2.new(1, -70, 0, -50),
        Position = UDim2.new(0, 70, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true
    }), {
        CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
        CreateElement("Frame", {
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
            Transparency = 0.7,
            Size = UDim2.new(1, 0, 0, 0),
            Name = "Stroke"
        }),
        SetChildren(CreateElement("Frame", {
            Size = UDim2.new(1, -20, 0, 10),
            Position = UDim2.new(0, 10, 0, 30),
            BackgroundTransparency = 0.9,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        }), {
            CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
            CreateElement("UIStroke", {
                Color = Color3.fromRGB(20, 20, 20),
                Thickness = 1,
                Transparency = 0.7
            }),
            SetChildren(CreateElement("Frame", {
                BackgroundColor3 = Color3.fromRGB(0, 240, 0),
                Transparency = 1,
                Size = UDim2.new(0, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Name = "Bar"
            }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})})
        }),
        CreateElement("TextLabel", {
            Text = "Your Toys Limit",
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 15,
            TextColor3 = Color3.fromRGB(240, 240, 240),
            Position = UDim2.new(0, 60, 0, 16)
        }),
        CreateElement("TextLabel", {
            Text = "0/"..tostring(LocalPlayer.ToysLimitCap.Value),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 15,
            TextColor3 = Color3.fromRGB(240, 240, 240),
            Position = UDim2.new(1, -28, 0, 16),
            Name = "Counter"
        })
    })

    local SubTabHolder = SetChildren(CreateElement("Frame", {
        Name = "SubTabHolder",
        Parent = MainWindow,
        Position = UDim2.new(0, 68, 0, 50),
        Size = UDim2.new(1, -68, 0, 52),
        Transparency = 1,
        ClipsDescendants = true
    }), {
        CreateElement("Frame", {
            Name = "Stroke",
            Position = UDim2.new(0, 0, 0, 50),
            Size = UDim2.new(1, 0, 0, 0.5),
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
            Transparency = 0.7
        })
    })

    local Watermark = SetChildren(CreateElement("Frame", {
        Name = "CoinsWatermark",
        Parent = ScreenGui,
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        Transparency = 0.3,
        Size = UDim2.new(0, 150, 0, 60),
        Position = UDim2.new(1, -160, 0, -50)
    }), {
        CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
        CreateElement("UIStroke", {
            Color = Color3.fromRGB(20, 20, 20),
            Thickness = 1,
            Transparency = 0.95
        }),
        CreateElement("TextLabel", {
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 16,
            Size = UDim2.new(1, -10, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            Text = string.format("Coins: %s\nFPS: %s\nPing: %s", PlayerGui.MenuGui.TopRight.CoinsFrame.CoinsDisplay.Coins.Text, "0", "0"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(231, 226, 154)
        }),
        CreateElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 50, 0, 50),
            Position = UDim2.new(1, -55, 0, 4),
            Image = "rbxassetid://10709753149",
            Visible = false,
            ImageColor3 = Color3.fromRGB(220, 50, 0)
        })
    })

    local BuyFrame = SetChildren(CreateElement("Frame", {
        Name = "BuyFrame",
        Parent = MainWindow,
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        Transparency = 0.2,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        Visible = false,
        ZIndex = -10
    }), {
        CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
        SetChildren(CreateElement("TextButton", {
            Name = "Buy",
            Size = UDim2.new(0.5, 15, 0, 30),
            Position = UDim2.new(0.5, -25, 1, -40),
            BackgroundColor3 = Color3.fromRGB(20, 115, 240),
            BackgroundTransparency = 0.5, 
            TextColor3 = Color3.fromRGB(240, 240, 240),
            Font = Enum.Font.GothamBlack,
            TextSize = 20,
            Text = "Buy"
        }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})}),
        SetChildren(CreateElement("TextButton", {
            Name = "Back",
            Size = UDim2.new(0.5, -100, 0, 30),
            Position = UDim2.new(0, 68, 1, -40),
            BackgroundColor3 = Color3.fromRGB(90, 90, 90),
            BackgroundTransparency = 0.5, 
            TextColor3 = Color3.fromRGB(240, 240, 240),
            Font = Enum.Font.GothamBlack,
            TextSize = 20,
            Text = "Back"
        }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})}),
        CreateElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 180, 0, 180),
            Position = UDim2.new(0, 100, 0.5, -90),
            Image = "rbxassetid://71634501782424",
            ImageRectSize = Vector2.new(90, 90),
            Name = "ToyImage"
        }),
        CreateElement("TextLabel", {
            Name = "ToyName",
            TextColor3 = Color3.fromRGB(240, 240, 240),
            TextSize = 30,
            Font = Enum.Font.GothamBlack,
            Position = UDim2.new(0.5, 0, 0, 30)
        }),
        CreateElement("TextLabel", {
            Name = "ToyDescription",
            TextColor3 = Color3.fromRGB(240, 240, 240),
            TextSize = 24,
            Font = Enum.Font.GothamBlack,
            Position = UDim2.new(0.5, -100, 0, 0),
            TextWrapped = true,
            BackgroundTransparency = 1,
            Size = UDim2.new(0.5, 90, 1, -20)
        })
    })

    AddConnection(BuyFrame.Back.MouseButton1Click, function()
        for _, frame in Inventory.InvisibleFrames do
            if frame.Name == "InventorySpace" then continue end
            frame.Visible = true
        end
        BuyFrame.Visible = false
        Inventory.InvisibleFrames = {}
    end)
    AddConnection(BuyFrame.Buy.MouseButton1Click, function()
        if BuyFrame.Buy.Text == "Buy" then
            BuyToyRemoteFunction:InvokeServer(Inventory.CurrentShopToy)
            ChangeTab("Your Toys", TabHolder["Your Toys"])
        else
            ChangeTab("Your Toys", TabHolder["Your Toys"])
            local Tab = ItemContainer["Your Toys"]
            local Toy = Tab[Inventory.CurrentShopToy]
            local Color = Toy.BackgroundColor3
            Tab.CanvasPosition = Vector2.new(0, 0); task.wait(0.2)
            PlayTween(Tab, {0.5, Enum.EasingStyle.Quint}, {
                CanvasPosition = Vector2.new(0, Toy.AbsolutePosition.Y - (MainWindow.Size.X.Offset / 4))
            }); task.wait(0.6)
            Toy.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            for i = 1, 2 do
                PlayTween(Toy, {0.4, Enum.EasingStyle.Linear}, {
                    BackgroundTransparency = 0.2
                }); task.wait(0.4)
                PlayTween(Toy, {0.4, Enum.EasingStyle.Linear}, {
                    BackgroundTransparency = 1
                }); task.wait(0.4)
            end
            Toy.BackgroundColor3 = Color
        end
    end)
    AddConnection(MainWindow.TopBar.CloseButton.MouseButton1Click, function()
        MainWindow.Visible = false
        IsVisible = false
    end)
    AddConnection(UserInputService.InputBegan, function(input)
        if input.KeyCode == Enum.KeyCode.E then
            if UserInputService:GetFocusedTextBox() then return end
            IsVisible = not IsVisible
            task.spawn(function()
                while IsVisible do
                    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                    task.wait()
                end
            end)
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
            UserInputService.MouseIconEnabled = IsVisible
            MainWindow.Visible = IsVisible
            PlaySound(IsVisible and "Open" or "Close")
        end
    end)
    AddConnection(Watermark.TextLabel:GetPropertyChangedSignal("Text"), function()
        Watermark.Size = UDim2.new(0, Watermark.TextLabel.TextBounds.X + 20 + (Watermark.ImageLabel.Visible and 50 or 0), 0, Watermark.TextLabel.TextBounds.Y + 10)
        Watermark.Position = UDim2.new(1, -(Watermark.AbsoluteSize.X + 10), 0, -50)
    end)
    AddConnection(BuyFrame.ToyDescription:GetPropertyChangedSignal("Text"), function()
        BuyFrame.ToyDescription.Position = UDim2.new(0.5, -100, 0, 20)
    end)    

    function ChangeTab(Name, Button)
        local Tabs = {[1] = "Shop", [2] = "Your Toys", [3] = "Destroy Toys", [4] = "Settings"}
        local IndexTabs = {["Shop"] = 1, ["Your Toys"] = 2, ["Destroy Toys"] = 3, ["Settings"] = 4}
        PlaySound("Open")
        for _, frame in Inventory.InvisibleFrames do frame.Visible = true end
        for _, tabButton in TabHolder:GetChildren() do 
            if tabButton:IsA("Frame") then continue end
            PlayTween(tabButton.ImageLabel, 0.2, {ImageColor3 = Color3.fromRGB(155, 155, 155)})
        end; PlayTween(TabHolder[Name].ImageLabel, 0.2, {ImageColor3 = Color3.fromRGB(255, 255, 255)})
        BuyFrame.Visible = false
        Inventory.InvisibleFrames = {}
        task.spawn(function()
            if Name ~= "Settings" and Name ~= "Shop" then 
                InventoryBar.Visible = true
                PlayTween(InventoryBar, {0.3, Enum.EasingStyle.Quint}, {Size = UDim2.new(1, -70, 0, -50)})
                ItemContainer.Size = UDim2.new(1, -70, 1, -160)
            else 
                PlayTween(InventoryBar, {0.3, Enum.EasingStyle.Quint}, {Size = UDim2.new(1, -70, 0, 0)}); task.wait(0.3)
                InventoryBar.Visible = false 
            end 
        end)
        task.spawn(function()
            if Name ~= "Settings" and Name ~= "Destroy Toys" then 
                SubTabHolder.Visible = true
                PlayTween(SubTabHolder, {0.3, Enum.EasingStyle.Quint}, {Size = UDim2.new(1, -68, 0, 52)})
            else 
                ItemContainer.Size = UDim2.new(1, -70, 1, -100)
                PlayTween(SubTabHolder, {0.3, Enum.EasingStyle.Quint}, {Size = UDim2.new(1, -68, 0, 0)})
                task.wait(0.3)
                SubTabHolder.Visible = false
            end 
        end)
        Inventory.Tabs[Name].Visible = true
        local ContainerPositionY = 0
        local Index = IndexTabs[Name]
        for i, tab in Tabs do if i == Index then break end; ContainerPositionY += Inventory.Tabs[tab].AbsoluteSize.Y end
        if Name == "Destroy Toys" then ContainerPositionY += 150 
        elseif Name == "Settings" then ContainerPositionY += 250 
        elseif Name == "Shop" then ContainerPositionY -= 100 
        end
        PlayTween(ItemContainer, {0.3, Enum.EasingStyle.Linear}, {Position = UDim2.new(0, 71, 0, -ContainerPositionY)})
        MainWindow.TopBar.TabName.Text = Name
        Inventory.CurrentTab = Name
    end

    function MakeTab(TabName, TabIcon, TabPosition, Order)
        local TabButton = SetChildren(CreateElement("TextButton", {
            Size = UDim2.new(0, 60, 0, 80),
            Position = TabPosition,
            BackgroundTransparency = 1,
            Name = TabName,
            Parent = TabHolder,
            Text = ""
        }), {
            SetChildren(CreateElement("ImageLabel", {
                Image = TabIcon,
                Position = UDim2.new(0, 0, 0, 10),
                Size = UDim2.new(0, 60, 0, 60),
                ImageColor3 = TabName == "Your Toys" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(155, 155, 155),
                BackgroundTransparency = 1
            }), {
                CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
                CreateElement("UIStroke", {
                    Color = Color3.fromRGB(255, 255, 255),
                    Thickness = 2,
                    Transparency = 1
                })
            })
        })
        local TabFrame = SetChildren(CreateElement("ScrollingFrame", {
            Transparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            Parent = ItemContainer,
            Name = TabName,
            CanvasSize = UDim2.new(0, 0, 0, 100),
            LayoutOrder = Order
        }), {
            CreateElement("UIGridLayout", {
                CellSize = UDim2.new(0, 75, 0, 75),
                SortOrder = Enum.SortOrder.LayoutOrder
            }),
        })
        AddConnection(TabFrame.UIGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            TabFrame.CanvasSize = UDim2.new(0, 0, 0, TabFrame.UIGridLayout.AbsoluteContentSize.Y)
        end)
        AddConnection(TabButton.MouseButton1Down, function()
            ChangeTab(TabName, TabButton)
        end)
        AddConnection(TabButton.MouseEnter, function() 
            PlayTween(TabButton.ImageLabel, {0.3, Enum.EasingStyle.Quint}, {
                Size = UDim2.new(0, 65, 0, 65), 
                Position = UDim2.new(0, -4, 0, 10),
                ImageColor3 = TabName ~= Inventory.CurrentTab and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(255, 255, 255)
            }) 
            PlayTween(TabButton.ImageLabel.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 0.8})
        end)
        AddConnection(TabButton.MouseLeave, function() 
            PlayTween(TabButton.ImageLabel, {0.3, Enum.EasingStyle.Quint}, {
                Size = UDim2.new(0, 60, 0, 60), 
                Position = UDim2.new(0, -2, 0, 10),
                ImageColor3 = TabName ~= Inventory.CurrentTab and Color3.fromRGB(155, 155, 155) or Color3.fromRGB(255, 255, 255)
            }) 
            PlayTween(TabButton.ImageLabel.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 1})
        end)  
        Inventory.Tabs[TabName] = TabFrame
        TabFrame.Visible = true
        if TabName == "Your Toys" then ItemContainer.Position = UDim2.new(0, 71, 0, -TabFrame.AbsoluteSize.Y) end
    end

    function MakeSubTab(SubTabName, SubTabIcon, SubTabPosition)
        local SubTabButton = SetChildren(CreateElement("ImageButton", {
            Size = UDim2.new(0, 40, 0, 40),
            Position = SubTabPosition,
            BackgroundTransparency = 1,
            Image = SubTabIcon,
            Name = SubTabName,
            Parent = SubTabHolder,
            ImageColor3 = SubTabName ~= "All" and Color3.fromRGB(155, 155, 155) or Color3.fromRGB(255, 255, 255)
        }), {
            CreateElement("UICorner", {CornerRadius = UDim.new(0, 6)}),
            CreateElement("UIStroke", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 2,
                Transparency = 1
            })
        })
        local ToggleFrame, Toggled = nil, false
        if SubTabName == "Favorites" then
            ToggleFrame = SetChildren(CreateElement("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                Name = "ToggleFrame",
                Parent = SubTabButton,
                Transparency = 0.7,
                BackgroundColor3 = Color3.fromRGB(20, 20, 20),
                Visible = false,
                ZIndex = -1
            }), {
                CreateElement("UICorner", {CornerRadius = UDim.new(0, 6)})
            })
        end
        AddConnection(SubTabButton.MouseButton1Down, function()
            Inventory.CurrentSubTab = SubTabName
            if SubTabName == "Favorites" then
                PlaySound("Select")
                PlayTween(ToggleFrame, {0.1, Enum.EasingStyle.Quint}, {
                    Transparency = Toggled and 1 or 0.7
                }); task.wait(0.1)
                Toggled = not Toggled
                ToggleFrame.Visible = Toggled
                Inventory.SelectingFavorites = Toggled
                if not Inventory.SelectingFavorites then
                    local Data = {}
                    for i, name in Inventory.Toys.FavoriteToys do 
                        Data[name] = {
                            Name = name,
                            LayoutOrderNonFav = Inventory.Toys.AlreadyHave[name].Order
                        }
                    end
                    writefile("InventoryPlusV2/Config/FavoritesSaves/Favorites.json", HttpService:JSONEncode(Data))
                end
            else
                PlaySound("Swap")
                for _, subTabButton in SubTabHolder:GetChildren() do
                    if subTabButton:IsA("Frame") then continue end
                    PlayTween(subTabButton, 0.2, {ImageColor3 = Color3.fromRGB(155, 155, 155)})
                end; PlayTween(SubTabHolder[SubTabName], 0.2, {ImageColor3 = Color3.fromRGB(255, 255, 255)})
                for i, toy in ItemContainer["Your Toys"]:GetChildren() do
                    if not toy:IsA("ImageButton") then continue end
                    local AllToys = Inventory.Toys.ToysTypes[SubTabName]
                    toy.Visible = table.find(AllToys, toy.Name) and true or false
                end
                for i, toy in ItemContainer["Shop"]:GetChildren() do
                    if not toy:IsA("ImageButton") then continue end
                    local AllToys = Inventory.Toys.ToysTypes[SubTabName]
                    toy.Visible = table.find(AllToys, toy.Name) and true or false
                end
            end
        end)
        AddConnection(SubTabButton.MouseEnter, function() 
            PlayTween(SubTabButton, {0.3, Enum.EasingStyle.Quint}, {
                Size = UDim2.new(0, 45, 0, 45),
                Position = SubTabPosition - UDim2.new(0, 2.5, 0, 2.5),
                ImageColor3 = SubTabName ~= Inventory.CurrentSubTab and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(255, 255, 255)
            }) 
            PlayTween(SubTabButton.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 0.8})
        end)
        AddConnection(SubTabButton.MouseLeave, function() 
            PlayTween(SubTabButton, {0.3, Enum.EasingStyle.Quint}, {
                Size = UDim2.new(0, 40, 0, 40),
                Position = SubTabPosition,
                ImageColor3 = SubTabName ~= Inventory.CurrentSubTab and Color3.fromRGB(155, 155, 155) or Color3.fromRGB(255, 255, 255)
            }) 
            PlayTween(SubTabButton.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 1})
        end)  
    end
end

local function UIWork()
    local ConnName = 0
    MakeTab("Shop", "rbxassetid://8657134912", UDim2.new(0, 5, 0.5, -155), 1)
    MakeTab("Your Toys", "rbxassetid://8657059521", UDim2.new(0, 5, 0.5, -80), 2)
    MakeTab("Destroy Toys", "rbxassetid://8845340609", UDim2.new(0, 5, 0.5, -5), 3)
    MakeTab("Settings", "rbxassetid://8657341581", UDim2.new(0, 5, 0.5, 70), 4)
    MakeSubTab("All", "http://www.roblox.com/asset/?id=8844782946", UDim2.new(0.5, -165, 0, 5))
    MakeSubTab("Food", "rbxassetid://8844245340", UDim2.new(0.5, -120, 0, 5))
    MakeSubTab("Furniture", "rbxassetid://8844148247", UDim2.new(0.5, -75, 0, 5))
    MakeSubTab("Lights", "rbxassetid://8844311089", UDim2.new(0.5, -30, 0, 5))
    MakeSubTab("Props", "rbxassetid://8656339114", UDim2.new(0.5, 15, 0, 5))
    MakeSubTab("Toys", "rbxassetid://8844659915", UDim2.new(0.5, 60, 0, 5))
    MakeSubTab("Favorites", "rbxassetid://10045503805", UDim2.new(1, -45, 0, 5))
    local FTAPMenu = PlayerGui:WaitForChild("MenuGui", 9e9)
    local Coins = FTAPMenu:WaitForChild("TopRight", 9e9):WaitForChild("CoinsFrame", 9e9):WaitForChild("CoinsDisplay", 9e9):WaitForChild("Coins", 9e9)
    local FTAPMenuScript = FTAPMenu.MenuAndToysNavigation
    FTAPMenuScript.Enabled, FTAPMenu.Enabled = false, false
    local InventoryV2 = CoreGui.InventoryPlusV2.MainWindow
    local SpaceUsed = InventoryV2.InventorySpace
    local SpaceUsedBar, SpaceUsedText = SpaceUsed.Frame.Bar, SpaceUsed.Counter
    local DestroyToys = InventoryV2.Container["Destroy Toys"]
    AddConnection(SpawnedInToys.ChildAdded, function(Toy1)
        local ToyButton = CreateElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = Inventory.Toys.AlreadyHave[Toy1.Name].Icon,
            Name = Toy1.Name,
            Parent = DestroyToys,
            ImageRectSize = Vector2.new(90, 90),
            ImageRectOffset = Inventory.Toys.AlreadyHave[Toy1.Name].RectOffset
        }); Inventory.LayoutOrderToys -= 1; ToyButton.LayoutOrder = Inventory.LayoutOrderToys
        ConnName += 1
        AddConnection(ToyButton.MouseButton1Click, function()
            PlayerGui.MenuGui.Menu.TabContents.ToyDestroy.Trash:Play()
            DestroyToy:FireServer(Toy1)
            task.delay(0.1, function()
                ToyButton:Destroy()
            end)
            RemoveConnection("ConnectionRemoving"..tostring(ConnName))
            RemoveConnection("ConnectionDelete"..tostring(ConnName))
        end, "ConnectionRemoving"..tostring(ConnName))
        AddConnection(Toy1.Destroying, function()
            ToyButton:Destroy()
            RemoveConnection("ConnectionRemoving"..tostring(ConnName))
            RemoveConnection("ConnectionDelete"..tostring(ConnName))
        end, "ConnectionRemoving"..tostring(ConnName))
    end)
    AddConnection(LocalPlayer.UsedToyPoints.Changed, function(Value)
        SpaceUsedText.Text = tostring(Value).."/"..tostring(LocalPlayer.ToysLimitCap.Value)
        PlayTween(SpaceUsedBar, {0.6, Enum.EasingStyle.Quint}, {
            Size = UDim2.new(0, (SpaceUsedBar.Parent.AbsoluteSize.X / LocalPlayer.ToysLimitCap.Value) * Value, 1, 0)
        })
        PlayTween(SpaceUsedBar, {0.6, Enum.EasingStyle.Linear}, {
            BackgroundColor3 = Color3.fromHSV(0.333 * (1 - (Value / LocalPlayer.ToysLimitCap.Value)), 1, 1)
        })
        if Value ~= 0 then
            SpaceUsedBar.Transparency = 0.2
        else
            while SpaceUsedBar.Parent.AbsoluteSize.X > 1 do task.wait() end
            SpaceUsedBar.Transparency = 1
        end
    end)
    local UsedValue = LocalPlayer.UsedToyPoints.Value; if UsedValue ~= 0 then
        SpaceUsedBar.Transparency = 0.2
        SpaceUsedText.Text = tostring(UsedValue).."/"..tostring(LocalPlayer.ToysLimitCap.Value)
        PlayTween(SpaceUsedBar, {0.6, Enum.EasingStyle.Quint}, {
            Size = UDim2.new(0, ((SpaceUsedBar.Parent.AbsoluteSize.X / LocalPlayer.ToysLimitCap.Value) * UsedValue) + 10, 1, 0)
        })
        PlayTween(SpaceUsedBar, {0.6, Enum.EasingStyle.Linear}, {
            BackgroundColor3 = Color3.fromHSV(0.333 * (1 - (UsedValue / LocalPlayer.ToysLimitCap.Value)), 1, 1)
        })
    end
    local DataPing = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
    local FPS, Ping = 999, 0
    local Frames, FPSUpdateTime = 0, tick()
    local CoinsWatermark = CoreGui.InventoryPlusV2.CoinsWatermark
    local TextLabel, ImageLabel = CoinsWatermark.TextLabel, CoinsWatermark.ImageLabel
    game:GetService("RunService").RenderStepped:Connect(function(ping) 
        Ping = DataPing:GetValueString(math.round(2 / ping)):split(" ")[1]
        Frames = Frames + 1
        local last_update = tick()
        if last_update - FPSUpdateTime > 0.3 then
            FPS = math.floor(Frames / (last_update - FPSUpdateTime))
            Frames = 0
            FPSUpdateTime = last_update
        end
    end)
    task.spawn(function() while task.wait(0.5) do
        TextLabel.Text = string.format("Coins: %s\nFPS: %s\nPing: %s", Coins.Text, FPS, math.round(tonumber(Ping)))
        ImageLabel.Visible = tonumber(Ping) >= 300 and true or false
    end end)
end

local function LoadAll()
    local MainWindow = CoreGui.InventoryPlusV2.MainWindow
    local Container = MainWindow.Container
    local BuyFrame = MainWindow.BuyFrame
    local AlreadySpawned = false
    
    for i, toy in Inventory.Toys.AlreadyHave do
        local SelectedToy = Inventory.Toys.AlreadyHave[i]
        local Toy = SetChildren(CreateElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = SelectedToy.Icon,
            Name = SelectedToy.Name,
            Parent = Container["Your Toys"],
            ImageRectSize = Vector2.new(90, 90),
            ImageRectOffset = SelectedToy.RectOffset,
            LayoutOrder = SelectedToy.Order
        }), {
            CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)}),
            CreateElement("UIStroke", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 2,
                Transparency = 1
            })
        })
        Inventory.Toys.RealToys[#Inventory.Toys.RealToys+1] = Toy
        if Toy.LayoutOrder <= 1000000 or Inventory.Toys.FavoriteToys[Toy.LayoutOrder] then
            SetChildren(CreateElement("ImageLabel", {
                Name = "Favorite",
                Parent = Toy,
                Size = UDim2.new(0.7, 0, 0.7, 0),
                Position = UDim2.new(0.3, 0, 0.3, 0),
                Image = "rbxassetid://10045503805",
                BackgroundTransparency = 1
            }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})})
            Toy.LayoutOrder = Toy.LayoutOrder - 1000000
        end
        AddConnection(Toy.MouseEnter, function() 
            PlayTween(Toy, {0.1, Enum.EasingStyle.Quint}, {
                ImageRectSize = Vector2.new(85, 85),
                ImageRectOffset = SelectedToy.RectOffset + Vector2.new(2.5, 2.5)
            }) 
            PlayTween(Toy.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 0.8})
        end)
        AddConnection(Toy.MouseLeave, function() 
            PlayTween(Toy, {0.1, Enum.EasingStyle.Quint}, {
                ImageRectSize = Vector2.new(90, 90),
                ImageRectOffset = SelectedToy.RectOffset
            }) 
            PlayTween(Toy.UIStroke, {0.3, Enum.EasingStyle.Quint}, {Transparency = 1})
        end)  
        AddConnection(Toy.MouseButton1Down, function()
            if Inventory.SelectingFavorites then
                if Toy:FindFirstChild("Favorite") then
                    Toy.Favorite:Destroy()
                    PlaySound("UnFavorite")
                    Inventory.Toys.FavoriteToys[Toy.LayoutOrder+1000000] = nil
                    while Inventory.SelectingFavorites do task.wait() end
                    Toy.LayoutOrder = Toy.LayoutOrder + 1000000
                    return
                end
                SetChildren(CreateElement("ImageLabel", {
                    Name = "Favorite",
                    Parent = Toy,
                    Size = UDim2.new(0.7, 0, 0.7, 0),
                    Position = UDim2.new(0.3, 0, 0.3, 0),
                    Image = "rbxassetid://10045503805",
                    BackgroundTransparency = 1
                }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})})
                Inventory.Toys.FavoriteToys[Toy.LayoutOrder] = Toy.Name
                PlaySound("Favorite")
                while Inventory.SelectingFavorites do task.wait() end
                Toy.LayoutOrder = Toy.LayoutOrder - 1000000
                return
            end
            PlaySound("Open")
            local Character = LocalPlayer.Character
            local Root = Character and Character:FindFirstChild("HumanoidRootPart")
            local Camera = workspace.CurrentCamera
            task.spawn(function()
                if AlreadySpawned then return end
                AlreadySpawned = true
                while LocalPlayer.CanSpawnToy.Value do task.wait() end
                PlayTween(MainWindow, 0.05, {Transparency = 0.3 * 1.4})
                while not LocalPlayer.CanSpawnToy.Value do task.wait() end
                PlayTween(MainWindow, 0.05, {Transparency = 0.3})
                AlreadySpawned = false
            end)
            task.spawn(SpawnToyRemoteFunction.InvokeServer, SpawnToyRemoteFunction, Toy.Name, Camera.CFrame, Root and Root.Rotation or Vector3.zero)
        end)
        if SelectedToy.IsDecoy == true then
            local Clone = SelectedToy.RealToy.ViewItemButton.ViewportFrame:Clone()
            Clone.Parent = Toy
        end
    end
    
    for i, toy in Inventory.Toys.ToBuy do
        local SelectedToy = Inventory.Toys.ToBuy[i]
        local Toy = SetChildren(CreateElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = SelectedToy.Icon,
            Name = SelectedToy.Name,
            Parent = Container["Shop"],
            ImageRectSize = Vector2.new(90, 90),
            ImageRectOffset = SelectedToy.RectOffset,
            ImageColor3 = SelectedToy.IconColor,
        }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})})
        local CoinsPrice = SelectedToy.RealToy.ViewItemButton.CoinsPrice:Clone()
        CoinsPrice.Parent = Toy
        if SelectedToy.IsDecoy == true then
            local Clone = SelectedToy.RealToy.ViewItemButton.ViewportFrame:Clone()
            Clone.Parent = Toy
        end
        AddConnection(Toy.MouseButton1Click, function()
            for _, frame in MainWindow:GetChildren() do
                if frame.Name == "TabHolder" then continue end
                if not frame:IsA("Frame") then continue end
                frame.Visible = false
                Inventory.InvisibleFrames[#Inventory.InvisibleFrames+1] = frame
            end
            BuyFrame.Visible = true
            BuyFrame.ToyImage.Image = SelectedToy.Icon
            BuyFrame.ToyImage.ImageRectOffset = SelectedToy.RectOffset
            BuyFrame.ToyImage.ImageRectSize = Vector2.new(90, 90)
            BuyFrame.ToyName.Text = SelectedToy.Name
            BuyFrame.ToyDescription.Text = SelectedToy.ToyDescription
            Inventory.CurrentShopToy = Toy.Name
            if table.find(Inventory.Toys.AlreadyHave, Toy.Name) then
                BuyFrame.Buy.BackgroundColor3 = Color3.fromRGB(20, 115, 240)
                BuyFrame.Buy.Text = "Buy"
            else
                BuyFrame.Buy.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                BuyFrame.Buy.Text = "View"
            end
        end)
    end
    
    for i, toy in Inventory.Toys.Spawned do
        local SelectedToy = Inventory.Toys.Spawned[i]
        local RandomConnName = tostring(math.random(10, 1000000))
        local Toy = SetChildren(CreateElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = SelectedToy.Icon,
            Name = SelectedToy.Name,
            Parent = Container["Destroy Toys"],
            ImageRectSize = Vector2.new(90, 90),
            ImageRectOffset = SelectedToy.RectOffset,
            ImageColor3 = SelectedToy.IconColor,
        }), {CreateElement("UICorner", {CornerRadius = UDim.new(0, 10)})})
        if SelectedToy.IsDecoy == true then
            local Clone = SelectedToy.RealToy.ViewItemButton.ViewportFrame:Clone()
            Clone.Parent = Toy
        end
        AddConnection(Toy.MouseButton1Click, function()
            PlayerGui.MenuGui.Menu.TabContents.ToyDestroy.Trash:Play()
            DestroyToy:FireServer(SpawnedInToys:FindFirstChild(SelectedToy.RealToy.Name))
            task.delay(0.1, function()
                Toy:Destroy()
            end)
            RemoveConnection("ConnectionDelete"..RandomConnName)
            RemoveConnection("ConnectionRemoving"..RandomConnName)
        end, "ConnectionDelete"..RandomConnName)
        AddConnection(Toy.Destroying, function()
            Toy:Destroy()
            RemoveConnection("ConnectionRemoving"..RandomConnName)
            RemoveConnection("ConnectionRemoving"..RandomConnName)
        end, "ConnectionRemoving"..RandomConnName)
    end
end

CreateMainWindow()
UIWork()
LoadAll()

print("✅ InventoryPlus V2 loaded successfully!")
