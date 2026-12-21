"
I am the default layout for objects.

I contain a fixed number of Slots.
Instances of classes using this kind of layout have always the same size.
"
Class {
	#name : 'FixedLayout',
	#superclass : 'PointerLayout',
	#category : 'Kernel-CodeModel-Layout',
	#package : 'Kernel-CodeModel',
	#tag : 'Layout'
}

{ #category : 'instance creation' }
FixedLayout class >> extending: superLayout scope: aScope host: aClass [
	"FixedLayout is the default: the layout of the superclass decides which layout to use.
	A subclass of FixedLayout is used only if the class definition asks for it, so take it"

	| newLayout |
	newLayout := self == FixedLayout
		             ifTrue: [ superLayout extend: aScope ]
		             ifFalse: [ superLayout extend: aScope withFixedLayout: self ].
	^ newLayout
		  host: aClass;
		  yourself
]

{ #category : 'extending' }
FixedLayout >> extend: aScope withFixedLayout: aLayoutClass [

	^ aLayoutClass new slotScope: aScope
]

{ #category : 'format' }
FixedLayout >> instanceSpecification [
	^ self hasFields
		ifTrue: [ 1 ]
		ifFalse: [ 0 ]
]

{ #category : 'testing' }
FixedLayout >> isFixedLayout [
	^true
]
