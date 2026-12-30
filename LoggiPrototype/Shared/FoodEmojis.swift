/// The emojis to pick from on Choose emoji, with the words that find them. iPhone has no search of its own for this.
struct FoodEmoji: Identifiable {
    let emoji: String
    let words: String
    var id: String { emoji }

    struct Group: Identifiable {
        let name: String
        let emojis: [FoodEmoji]
        var id: String { name }
    }

    static func matching(_ search: String) -> [FoodEmoji] {
        let typed = search.lowercased().split(separator: " ")
        return groups.flatMap(\.emojis).filter { emoji in
            // Every typed word has to start one of the emoji's words
            typed.allSatisfy { part in emoji.words.split(separator: " ").contains { $0.hasPrefix(part) || part == "\($0)s" } }
        }
    }

    static let groups = [
        Group(name: "Food", emojis: list("""
            🍳 fried egg eggs breakfast pan
            🥞 pancakes breakfast syrup
            🧇 waffles breakfast syrup
            🥓 bacon breakfast meat
            🍞 bread toast loaf
            🥐 croissant pastry breakfast
            🥯 bagel bread cream cheese
            🥨 pretzel snack
            🧀 cheese
            🥚 egg eggs boiled
            🥪 sandwich lunch
            🌮 tacos mexican
            🌯 burrito wrap mexican
            🥙 pita kebab falafel gyro wrap
            🍔 burger hamburger cheeseburger
            🍟 fries french chips potato
            🍕 pizza slice
            🌭 hot dog hotdog sausage
            🥗 salad green lettuce
            🍝 pasta spaghetti noodles
            🍜 ramen noodles soup pho
            🍲 soup stew broth pot
            🍛 curry rice
            🍣 sushi salmon fish
            🍱 bento box lunch rice
            🥟 dumplings gyoza
            🍤 fried shrimp tempura prawn
            🍙 onigiri rice ball
            🍚 rice bowl
            🥘 paella stew pan
            🍗 chicken drumstick leg meat
            🍖 meat ribs bone
            🥩 steak beef meat
            🧆 falafel meatballs
            🫔 tamale mexican
            🥖 baguette bread french
            🫓 flatbread naan pita bread
            🥣 cereal oatmeal porridge bowl yogurt
            🫕 fondue cheese pot
            🥫 canned beans soup tin
            🍢 oden skewer
            🍘 rice cracker
            🦐 shrimp prawn seafood
            🦞 lobster seafood
            🦀 crab seafood
            🦑 squid calamari seafood
            🍿 popcorn snack movie
            🥡 takeout noodles chinese box
            🥠 fortune cookie
            """)),
        Group(name: "Fruit and vegetables", emojis: list("""
            🍎 apple red fruit
            🍏 apple green fruit
            🍐 pear fruit
            🍊 orange tangerine mandarin fruit
            🍋 lemon fruit
            🍌 banana fruit
            🍉 watermelon fruit
            🍇 grapes fruit
            🍓 strawberry strawberries berries fruit
            🫐 blueberry blueberries berries fruit
            🍈 melon honeydew fruit
            🍒 cherry cherries fruit
            🍑 peach fruit
            🥭 mango fruit
            🍍 pineapple fruit
            🥥 coconut fruit
            🥝 kiwi fruit
            🍅 tomatoes vegetable
            🫒 olives
            🥑 avocado guacamole
            🍆 eggplant aubergine vegetable
            🥔 potatoes vegetable
            🥕 carrots vegetable
            🌽 corn vegetable
            🌶️ chili hot pepper spicy
            🫑 bell pepper vegetable
            🥒 cucumber pickle vegetable
            🥬 lettuce cabbage greens spinach kale vegetable
            🥦 broccoli vegetable
            🧄 garlic
            🧅 onions vegetable
            🥜 peanuts nuts butter
            🫘 beans
            🌰 chestnuts nuts
            🍄 mushrooms
            """)),
        Group(name: "Sweets", emojis: list("""
            🍦 ice cream soft serve whipped
            🍧 shaved ice dessert
            🍨 ice cream sundae
            🍩 donuts doughnut
            🍪 cookies biscuit chocolate chip
            🎂 birthday cake
            🍰 cake shortcake cheesecake slice
            🧁 cupcake muffin
            🥧 pie
            🍫 chocolate bar
            🍬 candy sweets
            🍭 lollipop candy
            🍮 custard pudding flan
            🍯 honey
            """)),
        Group(name: "Drinks", emojis: list("""
            ☕️ coffee latte tea cappuccino espresso hot chocolate drink
            🍵 tea matcha green drink
            🧋 bubble tea boba milk drink
            🥛 milk glass oat drink
            🥤 soda cola soft drink juice smoothie shake
            🧃 juice box apple drink
            🧉 mate drink
            🍺 beer drink
            🍻 beers cheers drink
            🍷 wine red drink
            🥂 champagne prosecco toast drink
            🍸 cocktail martini drink
            🍹 tropical cocktail drink juice
            🍾 champagne bottle drink
            🫖 teapot tea drink
            🥃 whiskey whisky drink
            🍶 sake drink
            🧊 ice water
            """)),
    ]

    private static func list(_ lines: String) -> [FoodEmoji] {
        lines.split(separator: "\n").map { line in
            let parts = line.split(separator: " ", maxSplits: 1)
            return FoodEmoji(emoji: String(parts[0]), words: String(parts[1]))
        }
    }
}
