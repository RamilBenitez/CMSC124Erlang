-module(benitezvilla).
-compile(export_all).


%connect two nodes
user1() ->
    Name = io:get_line("Enter Your Name: "),  %gets the name of the user
    TName = string:trim(Name), %removes space
    register1(TName).
register1(TName) ->
    case nodes() of
        [Head|Tail] ->
            register(person1, spawn(benitezvilla, loop1,[1, Head, TName]));
        [] ->
            register1(TName)
    end.

user2(Node) ->
    Name = io:get_line("Enter Your Name: "),
    TName = string:trim(Name), 
    net_adm:ping(Node),
    register(person2, spawn(benitezvilla, loop2,[1, Node, TName])).


loop1(N, Node, Name)->
    spawn(fun() -> sending_message1(N, Node, Name) end),
    receive_message1(N, Node, Name).

loop2(N, Node, Name)->
    spawn(fun() -> sending_message2(N, Node, Name) end),
    receive_message2(N, Node, Name).


sending_message1(0, Node, Name) -> 
    io:format("you disconnected ~n"),
    receive_message1(0, Node, Name);
sending_message1(N, Node, Name) -> 
    Message = rpc:call(Node, io, get_line, ["Enter Message: "]), %gets the message of the user
    TMessage = string:trim(Message),
    {person2, Node} ! {person1, Name, TMessage},
    if 
        TMessage =:= "bye" -> %disconnect using bye 
            sending_message1(0, Node, Name);
        true ->
            sending_message1(N, Node, Name)
    end.

sending_message2(0, Node, Name) -> 
    io:format("you disconnected ~n"),
    receive_message2(0, Node, Name);
sending_message2(N, Node, Name) -> 
    Message = io:get_line ("Enter Message "), %gets the message of the user
    TMessage = string:trim(Message),
    {person1, Node} ! {person2, Name, TMessage},
    if 
        TMessage =:= "bye" -> %disconnect using bye 
            sending_message2(0, Node, Name);
        true ->
            sending_message2(N, Node, Name)
    end.


receive_message1(0, Node, Name) ->
    io:format("Your partner disconnected ~n"),
    halt();
receive_message1(N, Node, Name) ->
    receive
        {person2, Sender, Message} ->
            TSender = string:trim(Sender),
            TMessage = string:trim(Message),
            if
                TMessage =:= "bye" -> %disconnect using bye 
                    receive_message1(0, Node, Name); 
                true -> %prints messgae
                    io:format("~s: ~s ~n", [TSender, TMessage]),
                    receive_message1(N, Node, Name)
            end
    end.

receive_message2(0, Node, Name) ->
    io:format("Your partner disconnected ~n"),
    halt();
receive_message2(N, Node, Name) ->
    receive
        {person1, Sender, Message} ->
            TSender = string:trim(Sender),
            TMessage = string:trim(Message),
            if
                TMessage =:= "bye" -> %disconnect using bye 
                    receive_message2(0, Node, Name); 
                true -> %prints messgae
                    io:format("~s: ~s ~n", [TSender, TMessage]), 
                    receive_message2(N, Node, Name)
            end
    end.