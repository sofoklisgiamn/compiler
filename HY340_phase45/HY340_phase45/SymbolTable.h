
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
#include <string.h>
#include <stdint.h>
#ifndef SYMBOLTABLE_H
#define SYMBOLTABLE_H

unsigned int scope;

typedef enum {
    GLOBAL,
    LOKAL,
    FORMAL,
    USERFUNC,
    LIBFUNC
} SymbolType;

typedef enum {
    VARIABLE,
    FUNKTION
} EntryType;




typedef struct {
    char* name;
    int scope;
    unsigned int offset;
    unsigned int line;
    SymbolType type;
    EntryType entryType;
    int isActive;
    char * Space;
    int FuncVarNumber;
    unsigned int taddress;
} SymbolTableElement;



typedef struct {
    SymbolTableElement * entries;
    size_t size;
    size_t capacity;
} SymbolTable;


typedef struct SymbolTableElement_List_Node {
    SymbolTableElement* current;
    struct SymbolTableElement_List_Node* next;
} SymbolTableElement_List_Node;

typedef struct List {
    SymbolTableElement_List_Node* head;
} SymbolTableElement_List;

typedef struct StackNode {
    SymbolTableElement_List* list;
    struct StackNode* next;
} StackNode;

typedef struct {
    StackNode* top;
} Stack;


SymbolTableElement_List* createList() {
    SymbolTableElement_List* list =(SymbolTableElement_List *) malloc(sizeof(SymbolTableElement_List));
    list->head = NULL;
    return list;
}

void listInsert(SymbolTableElement_List* list, SymbolTableElement* variable) {
    SymbolTableElement_List_Node* node = (SymbolTableElement_List_Node*)malloc(sizeof(SymbolTableElement_List_Node));
    node->current =variable;
    node->next = list->head;
    list->head = node;
}

void printListHide(SymbolTableElement_List* list) {
    SymbolTableElement_List_Node* current = list->head;
    while (current) {
        printf("  - %s\n", current->current->name);
        current = current->next;
    }
}


Stack* createStack() {
    Stack* stack = (Stack *)malloc(sizeof(Stack));
    stack->top = NULL;
    return stack;
}

void push(Stack* stack, SymbolTableElement_List* list) {
    StackNode* node =(StackNode*) malloc(sizeof(StackNode));
    node->list = list;
    node->next = stack->top;
    stack->top = node;
}

SymbolTableElement_List* pop(Stack* stack) {
    if (!stack->top) return NULL;
    StackNode* temp = stack->top;
    SymbolTableElement_List* list = temp->list;
    stack->top = temp->next;
    free(temp);
    return list;
}


SymbolTable *  initSymbolTable(){
    SymbolTable *Table=(SymbolTable *)malloc(sizeof(SymbolTable));
    Table->entries = (SymbolTableElement*)malloc(20*sizeof(SymbolTableElement));
    Table->capacity = 20;
    Table->size = 0;
    return Table;
}

void insertElement(SymbolTableElement * x, SymbolTable* Table){
    assert(Table);
    if (Table->capacity == Table->size){
        Table->capacity = 2*Table->capacity;
        Table->entries = (SymbolTableElement * )realloc(Table->entries, sizeof(SymbolTableElement) * Table->capacity);
    }


    if (x->scope == 0 && x->type == LOKAL){
        Table->entries[Table->size].type = GLOBAL;
        x->type = GLOBAL;
    }else{
        Table->entries[Table->size].type = x->type;
    }
   
    Table->entries[Table->size].name = strdup(x->name);
    Table->entries[Table->size].scope = x->scope;
    Table->entries[Table->size].line = x->line;
    Table->entries[Table->size].entryType = x->entryType;
    Table->entries[Table->size].isActive = x->isActive;
        Table->entries[Table->size].FuncVarNumber=-1;

    Table->size++;
    
}



void insertElementWithOffset(SymbolTableElement * x, SymbolTable* Table){
    assert(Table);
    if (Table->capacity == Table->size){
        Table->capacity = 2*Table->capacity;
        Table->entries = (SymbolTableElement * )realloc(Table->entries, sizeof(SymbolTableElement) * Table->capacity);
    }


    if (x->scope == 0 && x->type == LOKAL){
        Table->entries[Table->size].type = GLOBAL;
        x->type = GLOBAL;
    }else{
        Table->entries[Table->size].type = x->type;
    }
   
    Table->entries[Table->size].name = strdup(x->name);
    Table->entries[Table->size].scope = x->scope;
    Table->entries[Table->size].line = x->line;
    Table->entries[Table->size].entryType = x->entryType;
    Table->entries[Table->size].isActive = x->isActive;
    Table->entries[Table->size].offset = x->offset;
    Table->entries[Table->size].FuncVarNumber=-1;
    Table->size++;
    
}


SymbolTableElement * convertIDtoSymbolTableElement(char * name,unsigned int ID_scope,unsigned int ID_line,SymbolType ID_type,EntryType ID_EntryType,int ID_isActive){
    SymbolTableElement * newElement = (SymbolTableElement *)malloc(sizeof(SymbolTableElement));
    newElement->name=strdup(name);
    newElement->scope=ID_scope;
    newElement->type=ID_type;
    newElement->entryType=ID_EntryType;
    newElement->isActive=ID_isActive;
    newElement->line=ID_line;
    return newElement;

}

SymbolTableElement * convertIDtoSymbolTableElementWithOffset(char * name,unsigned int ID_scope,unsigned int ID_line,SymbolType ID_type,EntryType ID_EntryType,int ID_isActive,unsigned int offset,char * Space){
    SymbolTableElement * newElement = (SymbolTableElement *)malloc(sizeof(SymbolTableElement));
    newElement->name=strdup(name);
    newElement->scope=ID_scope;
    newElement->type=ID_type;
    newElement->entryType=ID_EntryType;
    newElement->isActive=ID_isActive;
    newElement->line=ID_line;
    newElement->offset=offset;
    newElement->Space=strdup(Space);
    return newElement;

}


int FuncSearch(int CurrentScope,SymbolTable * Table){
   for(int i=0;i<Table->size;i++){
    if( Table->entries[i].scope==CurrentScope && Table->entries[i].isActive){
        return 1;
    }
   }
   return 0;
}

SymbolTableElement* FuncSearchWithName(char * funcname,int CurrentScope,SymbolTable * Table){
  
   for(int i=0;i<Table->size;i++){

   
    if(!strcmp(Table->entries[i].name,funcname) &&Table->entries[i].type==USERFUNC ){
        return &Table->entries[i];
    }
   }
   return NULL;
}


SymbolTableElement* LibFuncSearchWithName(char * funcname,int CurrentScope,SymbolTable * Table){
    
   for(int i=0;i<Table->size;i++){

  
    if(!strcmp(Table->entries[i].name,funcname) &&Table->entries[i].type==LIBFUNC ){
        return &Table->entries[i];
    }
   }
   return NULL;
}

int LookUpForElement(SymbolTableElement * x,SymbolTable * Table){
    int alreadyExists=0;
    for(int i=0;i<Table->size;i++){
        if(!strcmp(Table->entries[i].name,x->name) && Table->entries[i].scope==x->scope && Table->entries[i].isActive ){
            if(Table->entries[i].entryType!=x->entryType){
                return 2;
            }else{  
                alreadyExists=1;
                break;
            }
        }
    }
    if(alreadyExists){
        return 1;
    }else{
        //Den yparxei
        return 0;
    }
}


int LookUpForElementV2(SymbolTableElement * x,SymbolTable * Table){
    int alreadyExists=0;
    for(int i=0;i<Table->size;i++){
        if(!strcmp(Table->entries[i].name,x->name) && Table->entries[i].scope==x->scope && Table->entries[i].isActive &&Table->entries[i].type==x->type ){
            if(Table->entries[i].entryType!=x->entryType){
                return 2;
            }else{  
                alreadyExists=1;
                break;
            }
        }
    }
    if(alreadyExists){
        return 1;
    }else{
        //Den yparxei
        return 0;
    }
}



SymbolTableElement * LookUpForElementV3(SymbolTableElement * x,SymbolTable * Table){
    int alreadyExists=0;
    int i;
    for( i=0;i<Table->size;i++){
        if(!strcmp(Table->entries[i].name,x->name) && Table->entries[i].scope==x->scope && Table->entries[i].isActive &&Table->entries[i].type==x->type ){
            if(Table->entries[i].entryType!=x->entryType){
                
                return NULL;
            }else{  
                alreadyExists=1;
                break;
            }
        }
    }
    
    if(alreadyExists){
        return &Table->entries[i];
    }else{
        //Den yparxei
        return NULL;
    }
}


int checkIfShadows(char * name,SymbolTable * Table){
    for(int i=0;i<12;i++){
        if(!strcmp(Table->entries[i].name,name)){
            return 1;
        }
    }
    return 0;
}


void printError(int errorCode){

}



void HideForFunc(SymbolTable* Table, Stack* S){
    SymbolTableElement_List * L =  createList();
    for ( int i = 0; i < Table->size; i++ ){
        if(Table->entries[i].scope == scope  || Table->entries[i].scope == 0){
            continue;
        }
        else {
            if(Table->entries[i].isActive){
                Table->entries[i].isActive == 0;
                listInsert(L,&Table->entries[i]);
            }

        }

    }
    push(S,L);
}


void unHideForFunc(SymbolTable* Table, Stack* S){
    SymbolTableElement_List * L = pop(S);
    SymbolTableElement_List_Node * current = L->head;
    while(current != NULL){
        current->current->isActive = 1;
        current = current->next;
    }

}

void HideForBracket(SymbolTable* Table){
    for(int i=0;i<Table->size;i++){
        if(Table->entries[i].scope == scope){
            Table->entries[i].isActive = 0;
        }

    }
}


void printSymbolTable(const SymbolTable* Table) {
    if (Table == NULL) {
        fprintf(stderr, "Error: Table is NULL.\n");
        return;
    }
    if (Table->entries == NULL) {
        fprintf(stderr, "Error: Table->entries is NULL.\n");
        return;
    }

    // Βρίσκουμε το μέγιστο scope
    int maxScope = -1;
    for (size_t i = 0; i < Table->size; i++) {
        if (Table->entries[i].scope > maxScope) {
            maxScope = Table->entries[i].scope;
        }
    }
    

    // Για κάθε scope, εκτυπώνουμε τα σύμβολα που ανήκουν σε αυτό
    for (int s = 0; s <= maxScope; s++) {
        printf("-----------\n");
        printf(" Scope #%d\n", s);
        printf("-----------\n");

        for (int i = 0; i < Table->size; i++) {
            SymbolTableElement* entry = &Table->entries[i];
            if (entry->scope == s) {
                // Μετατρέπουμε συνδυαστικά type + entryType σε περιγραφή
                char* typeStr = "unknown";

                if (entry->type == LIBFUNC) {
                    typeStr = "library function";
                }
                else if (entry->type == USERFUNC) {
                    typeStr = "user function";
                }
                else if (entry->type == GLOBAL && entry->entryType == VARIABLE) {
                    typeStr = "global variable";
                }
                else if (entry->type == LOKAL && entry->entryType == VARIABLE) {
                    typeStr = "local variable";
                }
                else if (entry->type == FORMAL && entry->entryType == VARIABLE) {
                    typeStr = "formal argument";
                }

                printf("\"%s\" [%s] (line %d) (scope %d)\n",
                       entry->name,
                       typeStr,
                       entry->line,
                       entry->scope);
            }
        }
    }
}

void setFuncVarCounter(char* funcName,int currentScope,int num,SymbolTable * Table){
    SymbolTableElement * func=FuncSearchWithName(funcName,currentScope,Table);

   
    if(func==NULL){
        
        return;
    }
    
 
    func->FuncVarNumber=num;
 
    return;
}


/*void printSymbolTable(const SymbolTable* Table) {
    printf("Symbol Table Contents:\n");
    printf("---------------------------------------------------\n");
    printf("| %-20s | %-10s | %-10s | %-10s | %-10s |\n", "Name", "Scope", "Line", "Type", "EntryType");
    printf("---------------------------------------------------\n");

    int maxScope = -1;
    for (size_t i = 0; i < Table->size; i++) {
        if (Table->entries[i].scope > maxScope) {
            maxScope = Table->entries[i].scope;
        }
    }

    for(unsigned int s=0;s<maxScope;s++){
        for (size_t i = 0; i < Table->size; i++) {
            const SymbolTableElement* entry = &Table->entries[i];
            
            const char* typeStr;
            switch (entry->type) {
                case GLOBAL: typeStr = "GLOBAL"; break;
                case LOKAL: typeStr = "LOCAL"; break;
                case FORMAL: typeStr = "FORMAL"; break;
                case USERFUNC: typeStr = "USERFUNC"; break;
                case LIBFUNC: typeStr = "LIBFUNC"; break;
                default: typeStr = "UNKNOWN"; break;
            }

            const char* entryTypeStr;
            switch (entry->entryType) {
                case VARIABLE: entryTypeStr = "VARIABLE"; break;
                case FUNKTION: entryTypeStr = "FUNCTION"; break;
                default: entryTypeStr = "UNKNOWN"; break;
            }
            if(entry->scope==s){
                printf("| %-20s | %-10d | %-10d | %-10s | %-10s | isActive=%d |\n", 
                    entry->name, entry->scope, entry->line, typeStr, entryTypeStr,entry->isActive);
            }
        }
    }
    printf("---------------------------------------------------\n");
}*/

#endif