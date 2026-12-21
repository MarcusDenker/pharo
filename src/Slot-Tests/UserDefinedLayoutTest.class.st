"
I test classes with a user defined layout. The layout has to be used, inherited, printed and saved.
"
Class {
	#name : 'UserDefinedLayoutTest',
	#superclass : 'SlotSilentTest',
	#category : 'Slot-Tests-ClassBuilder',
	#package : 'Slot-Tests',
	#tag : 'ClassBuilder'
}

{ #category : 'helpers' }
UserDefinedLayoutTest >> makeSubclassOf: aSuperclass layout: aLayoutClass [

	^ self make: [ :builder |
		  builder
			  superclass: aSuperclass;
			  name: self anotherClassName;
			  layoutClass: aLayoutClass;
			  slots: { #b } ]
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testCannotExtendVariable [

	aClass := self makeWithLayout: VariableLayout andSlots: { #a }.
	self should: [ self makeSubclassOf: aClass layout: UserDefinedFixedLayoutForTest ] raise: IncompatibleLayoutConflict
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testLayoutIsInherited [

	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.
	anotherClass := self makeSubclassOf: aClass layout: FixedLayout.

	self assert: anotherClass classLayout class equals: UserDefinedFixedLayoutForTest.
	self assert: anotherClass allSlots size equals: 2
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testLayoutIsPrintedInDefinition [

	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.

	self assert: (aClass definitionString includesSubstring: 'layout: UserDefinedFixedLayoutForTest;').
	aClass := self makeWithLayout: FixedLayout andSlots: { #a }.
	self deny: (aClass definitionString includesSubstring: 'layout:')
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testLayoutIsUsed [

	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.

	self assert: aClass classLayout class equals: UserDefinedFixedLayoutForTest.
	self assert: aClass slotNames asArray equals: #( #a ).
	aClass classLayout checkIntegrity
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testLayoutIsUsedBelowClassWithSlots [

	aClass := self makeWithLayout: FixedLayout andSlots: { #a }.
	anotherClass := self makeSubclassOf: aClass layout: UserDefinedFixedLayoutForTest.

	self assert: aClass classLayout class equals: FixedLayout.
	self assert: anotherClass classLayout class equals: UserDefinedFixedLayoutForTest.
	self assert: anotherClass allSlots size equals: 2.
	anotherClass classLayout checkIntegrity
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testMonticelloDefinition [

	| definition |
	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.
	definition := aClass asClassDefinition.

	self assert: definition type equals: #UserDefinedFixedLayoutForTest.
	self assert: definition layoutClassName equals: #UserDefinedFixedLayoutForTest.
	"the layout class has to be loaded first"
	self assert: (definition requirements includes: #UserDefinedFixedLayoutForTest)
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testMonticelloLoad [

	| definition |
	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.
	definition := aClass asClassDefinition.
	aClass := self makeWithLayout: FixedLayout andSlots: { #a. #c }.

	aClass := definition createClassInEnvironment: nil.
	self assert: aClass classLayout class equals: UserDefinedFixedLayoutForTest.
	self assert: aClass slotNames asArray equals: #( #a )
]

{ #category : 'tests' }
UserDefinedLayoutTest >> testTonelRoundTrip [

	| definition tonel |
	aClass := self makeWithLayout: UserDefinedFixedLayoutForTest andSlots: { #a }.
	definition := aClass asClassDefinition.
	tonel := String streamContents: [ :stream | TonelWriter new writeClassDefinition: definition on: stream ].

	self assert: (TonelParser parseString: tonel) first type equals: #UserDefinedFixedLayoutForTest
]
