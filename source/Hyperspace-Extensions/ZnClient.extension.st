Extension { #name : 'ZnClient' }

{ #category : '*Hyperspace-Extensions' }
ZnClient >> logLevel [

	^ logLevel
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> query [
	"Execute an HTTP QUERY the request set up and return the response #contents."

	^ ZnRequest supportQUERYDuring: [
		  self
			  method: #QUERY;
			  execute
		  ]
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> resetRequest [
  "Forget the last request and its response, so I can be reused for an unrelated request keeping my connection open.
  Starting with an empty request is not enough, because I use the last request and response to decide if the
  connection can be reused:
  - The new request keeps the scheme, host and port of the last URL. #url: compares them with the ones of the next
    URL, and closes the connection if they changed. Without them the next request would be sent to the last server,
    whatever its URL is. The rest of the URL is not needed, and can include sensitive data.
  - The response can't be nil, because #canReuseConnection asks it if its body was completely read. An empty one
    answers that it was, and doesn't expose the contents of the last response.
  - That's not always true when streaming, and the rest of the body would be taken for the next response. So in that
    case close the connection."

  | lastUrl |
  self streaming ifTrue: [ self close ].
  lastUrl := request url.
  request := ZnRequest empty.
  lastUrl ifNotNil: [
      request url: ( ZnUrl new
            scheme: lastUrl scheme;
            host: lastUrl host;
            port: lastUrl port;
            yourself )
    ].
  response := ZnResponse new
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> setAccept: object [

	request setAccept: object
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> setIfMatchTo: etag [

	request setIfMatchTo: etag
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> setIfNoneMatchTo: etag [

	request setIfNoneMatchTo: etag
]

{ #category : '*Hyperspace-Extensions' }
ZnClient >> setLogLevelAtLeastTo: integer [

	self logLevel: (integer max: logLevel)
]
