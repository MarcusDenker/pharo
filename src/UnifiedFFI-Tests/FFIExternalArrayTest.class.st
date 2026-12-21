"
Tests for FFIExternalArray
"
Class {
	#name : 'FFIExternalArrayTest',
	#superclass : 'TestCase',
	#category : 'UnifiedFFI-Tests-Tests',
	#package : 'UnifiedFFI-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
FFIExternalArrayTest >> testAt [
	| externalArray |

	externalArray := FFIExternalArray newType: 'int' size: 10.
	self assert: externalArray size equals: 10.
	1 to: 10 do: [ :index | self assert: (externalArray at: index) equals: 0 ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testAtPut [
	| externalArray |

	externalArray := FFIExternalArray newType: 'int' size: 1.
	externalArray at: 1 put: 42.
	self assert: (externalArray at: 1) equals: 42
]

{ #category : 'tests' }
FFIExternalArrayTest >> testExternalAt [
	| externalArray |

	[
	 	externalArray := FFIExternalArray externalNewType: 'int' size: 10.
		self assert: externalArray size equals: 10.
		"External is not initialized, so I cannot check for contents unless I assign them"
		1 to: 10 do: [ :index | externalArray at: index put: 0 ].
		"Testing accessing"
		1 to: 10 do: [ :index | self assert: (externalArray at: index) equals: 0 ].
	] ensure: [
		externalArray free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testExternalAtPut [
	| externalArray |

	[
		externalArray := FFIExternalArray externalNewType: 'int' size: 1.
		externalArray at: 1 put: 42.
		self assert: (externalArray at: 1) equals: 42 ]
	ensure: [
		externalArray free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testExternalAtPutFloat [
	| random array |
	random := Random new.
	[
		array := FFIExternalArray externalNewType: 'float' size: 10.
		1 to: 10 do: [ :index | array at: index put: random next ].
		1 to: 10 do: [ :index | self assert: (array at: index) isFloat ] ]
	ensure: [ array free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testReadArrayOfSize [

	| integers externalArray |
	integers := (100 to: 200) asArray.
	[ externalArray := FFIExternalArray externalNewType: #int size: integers size.
	integers withIndexDo: [ :each :index | externalArray at: index put: each ].

	self
		assert: (externalArray getHandle readArrayOf: #int size: 70)
		equals: (integers first: 70) ]
		ensure: [ externalArray free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testReadArrayOfUntil [
	| n interval externalArray |
	n := 10.
	interval := 1 to: n.
	[ externalArray := FFIExternalArray externalNewType: #int size: n.
	interval do: [ :each | externalArray at: each put: n - each + 1 ].
	self
		assert:
			(externalArray getHandle readArrayOf: #int until: [ :each :i | i > n ])
		equals: interval reversed ]
		ensure: [ externalArray free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testResolveType [
	self assert: (FFIExternalArray resolveType: 'int') class equals: FFIInt32.
	self assert: (FFIExternalArray resolveType: 'String') class equals: FFIExternalString.
	self assert: (FFIExternalArray resolveType: 'char') class equals: FFICharacterType.
	self assert: (FFIExternalArray resolveType: 'void *') class equals: FFIVoid.
	self assert: (FFIExternalArray resolveType: 'void *') pointerArity equals: 1.
	self assert: (FFIExternalArray resolveType: FFIUInt16) class equals: FFIUInt16.
	self assert: (FFIExternalArray resolveType: String) class equals: FFIExternalString
]

{ #category : 'helpers' }
FFIExternalArrayTest >> withArrayOf: aType do: aBlock [

	"Test arrays in image memory and in external memory"

	| externalArray |
	aBlock value: (FFIExternalArray newType: aType size: 3).
	externalArray := FFIExternalArray externalNewType: aType size: 3.
	[ aBlock value: externalArray ] ensure: [ externalArray free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testAtPutConstantHandle [

	self withArrayOf: #FFIConstantHandle do: [ :array |
		1 to: 3 do: [ :index | array at: index put: (FFIConstantHandle fromInteger: index) ].
		self assert: (array at: 2) value equals: 2 ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testAtPutEnumeration [

	self withArrayOf: FFITestEnumeration do: [ :array |
		array at: 2 put: FFITestEnumeration BBB.
		self assert: (array at: 2) equals: FFITestEnumeration BBB ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testAtPutPointerToStructure [

	"As in the generated accessors, we can store the structure or its address"

	| structure |
	structure := FFITestStructure externalNew.
	[
	structure byte: 42.
	self withArrayOf: 'FFITestStructure *' do: [ :array |
		array at: 2 put: structure.
		self assert: (FFITestStructure fromHandle: (array at: 2)) byte equals: 42.
		array at: 3 put: structure getHandle.
		self assert: (FFITestStructure fromHandle: (array at: 3)) byte equals: 42 ] ] ensure: [ structure free ]
]

{ #category : 'tests' }
FFIExternalArrayTest >> testAtPutStructure [

	self withArrayOf: FFITestStructure do: [ :array |
		1 to: 3 do: [ :index | array at: index put: (FFITestStructure new byte: index; yourself) ].
		1 to: 3 do: [ :index | self assert: (array at: index) byte equals: index ] ]
]
