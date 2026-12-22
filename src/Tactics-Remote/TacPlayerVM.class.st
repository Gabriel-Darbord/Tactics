"
I run a player's host in a VM of its own, without a window, from an image that holds the game and the player's code. The image is only read: the VM never saves it.

	TacPlayerVM image: 'players/ann.image' asFileReference

copyThisImageTo: makes such an image from the one that runs, to play the AIs of this image apart.

I start VMs through the shell of macOS and Linux. The memory of a VM is limited (memoryLimit). Its output goes to a log file next to the image. A VM can still read files and use the network: a server must hold it in a container.
"
Class {
	#name : 'TacPlayerVM',
	#superclass : 'TacPlayerMachine',
	#instVars : [
		'image',
		'pid',
		'token',
		'log'
	],
	#category : 'Tactics-Remote',
	#package : 'Tactics-Remote'
}

{ #category : 'images' }
TacPlayerVM class >> copyThisImageTo: aFileReference [
	"Save a copy of this image, as it is now, as aFileReference, to start players' VMs from. This image goes on as before, unsaved. In the copy, the process that asks waits for ever: were it terminated, its ensure blocks would run a second time there, and delete a file this image still needs. Any other process goes on in the copy, so do this while nothing else runs, and not from the window's process."

	| file saved |
	file := aFileReference asFileReference.
	saved := Semaphore new.
	[ (Smalltalk backupImageInFileNamed: file fullName) isImageStarting ifFalse: [ saved signal ] ] fork.
	saved wait.
	^ file
]

{ #category : 'instance creation' }
TacPlayerVM class >> image: aFileReference [

	^ self new setImage: aFileReference asFileReference
]

{ #category : 'rules' }
TacPlayerVM class >> memoryLimit [
	"How much memory a VM may take for its objects, as the VM's option says it. It holds the image, and what TacPlayerProcess lets an AI take."

	^ '1G'
]

{ #category : 'accessing' }
TacPlayerVM >> log [
	"The file where the VM writes its output: next to its image, unless told otherwise."

	^ log
]

{ #category : 'accessing' }
TacPlayerVM >> log: aFileReference [
	"Two VMs of one image need a log each."

	log := aFileReference
]

{ #category : 'private' }
TacPlayerVM >> quoted: aString [
	"aString as one word for the shell."

	^ '''' , (aString copyReplaceAll: '''' with: '''\''''') , ''''
]

{ #category : 'initialization' }
TacPlayerVM >> setImage: aFileReference [

	image := aFileReference.
	log := image , 'log'
]

{ #category : 'host' }
TacPlayerVM >> startHostOn: aPort token: aString [

	OSPlatform current isWindows ifTrue: [ ^ self error: 'A player''s VM starts on macOS and Linux only' ].
	image exists ifFalse: [ ^ self error: 'There is no image ' , image fullName ].
	token := aString.
	pid := (LibC resultOfCommand:
		        ('{1} --headless --maxOldSpaceSize={2} {3} eval "TacPlayerHost connectTo: {4} token: ''{5}''" > {6} 2>&1 < /dev/null & echo $!'
			         format: {
					         (self quoted: Smalltalk vm fullPath).
					         self class memoryLimit.
					         (self quoted: image fullName).
					         aPort.
					         aString.
					         (self quoted: self log fullName) })) trimBoth
]

{ #category : 'host' }
TacPlayerVM >> stopHost [
	"Kill the VM. Its number may be another program's by now, if it ended long ago: its arguments must hold my token."

	pid ifNil: [ ^ self ].
	LibC runCommand: ('ps -p {1} -o args= | grep -q {2} && kill -9 {1}' format: {
				 pid.
				 token }).
	pid := nil
]
