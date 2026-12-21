Extension { #name : 'FixedLayout' }

{ #category : '*Monticello-Model' }
FixedLayout class >> mcTypeSymbol [ 
	"#normal is the default. User defined subclasses are encoded with their name, see super"
	^ self == FixedLayout
		ifTrue: [ #normal ]
		ifFalse: [ super mcTypeSymbol ]
]
