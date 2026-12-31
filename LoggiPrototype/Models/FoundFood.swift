import FoundationModels

@Generable struct FoundFood {
	@Guide(description: "Short name under 20 letters with a capital first letter, like Oat latte")
	var name: String
	
	@Guide(description: "One emoji that fits")
	var emoji: String

	@Guide(description: "How many there are, like 2 for two eggs")
	var count: Int
	
	@Guide(description: "Size of one, like 1 medium or 200 g")
	var portion: String

	@Guide(description: "Calories for one of them")
	var caloriesEach: Int
}
