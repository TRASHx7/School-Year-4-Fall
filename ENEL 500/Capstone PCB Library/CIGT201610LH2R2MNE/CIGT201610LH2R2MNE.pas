{ ==========================================================================
  Samsung CIGT201610LH2R2MNE (2.2 uH power inductor, 2016 metric / 0806): Altium footprint and schematic symbol
  Generated from: Samsung Electro-Mechanics CIGT201610LH2R2MNE Specification Sheet p. 1: Recommended Land Pattern, Dimension and Description tables
  Generated on:   2026-12-22

  HOW TO USE (Altium Designer)
  1. Open or create a PCB Library (File > New > Library > PCB Library). Click its
     tab so it is the active document, then File > Run Script > Browse > From file,
     pick CIGT201610LH2R2MNE.PrjScr and run CreateFootprint.
  2. Open or create a Schematic Library, click its tab, then File > Run Script and
     run CreateSymbol.
  Do not use the Run button in the script editor: the script itself is then the
  active document and the library is not found.
  If you edit this file after Altium has loaded it, Altium keeps running the old
  copy: close the script project in Altium first, or load a renamed copy.
  3. Save both libraries. The symbol links to footprint 'SEMCO_IND_2016_0806_H1.0', so keep the
     PcbLib in the same project or add it to your installed libraries.

  Footprint coordinates are in millimetres, top view, origin at the package
  centre, +Y up. Symbol coordinates are in mils.
  ========================================================================== }

{ ---------------------------------------------------------------- footprint }

Var
    FpLib     : IPCB_Library;
    SymComp   : ISch_Component;
    MaskExpMM : Double;
    SetMask   : Integer;
    Step      : String;

Function X0(V : Double) : Integer;
Begin
    Result := FpLib.Board.XOrigin + MMsToCoord(V);
End;

Function Y0(V : Double) : Integer;
Begin
    Result := FpLib.Board.YOrigin + MMsToCoord(V);
End;

Procedure AddToComp(Comp : IPCB_LibComponent; Obj : IPCB_Primitive);
Begin
    Comp.AddPCBObject(Obj);
    PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast,
        PCBM_BoardRegisteration, Obj.I_ObjectAddress);
End;

{ Shape: 1 = round/oval, 0 = rectangular.  HoleMM > 0 makes a plated through-hole
  pad on all layers.  NoPaste: 1 removes the pad's own paste. }
Procedure AddPad(Comp : IPCB_LibComponent; PadName : String; X, Y, W, H : Double; Shape : Integer; HoleMM, RotDeg : Double; NoPaste : Integer);
Var
    Pad   : IPCB_Pad;
    Cache : TPadCache;
Begin
    Pad := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
    Pad.Mode := ePadMode_Simple;
    If HoleMM > 0 Then
    Begin
        Pad.Layer    := eMultiLayer;
        Pad.HoleSize := MMsToCoord(HoleMM);
    End
    Else
    Begin
        Pad.Layer    := eTopLayer;
        Pad.HoleSize := 0;
    End;
    Pad.X        := X0(X);
    Pad.Y        := Y0(Y);
    Pad.TopXSize := MMsToCoord(W);
    Pad.TopYSize := MMsToCoord(H);
    If Shape = 1 Then Pad.TopShape := eRounded Else Pad.TopShape := eRectangular;
    Pad.Rotation := RotDeg;
    Pad.Name     := PadName;
    AddToComp(Comp, Pad);
    If (SetMask = 0) And (NoPaste = 0) Then Exit;
    { AD25: the Pad.SolderMaskExpansion / Pad.PasteMaskExpansion setters crash the
      scripting system with an access violation. Set the values through the pad
      cache instead, after the pad is in the component. }
    Pad.BeginModify;
    Cache := Pad.GetState_Cache;
    If SetMask = 1 Then
    Begin
        Cache.SolderMaskExpansion      := MMsToCoord(MaskExpMM);
        Cache.SolderMaskExpansionValid := eCacheManual;
    End;
    If NoPaste = 1 Then
    Begin
        Cache.PasteMaskExpansion      := -MMsToCoord(W + H);
        Cache.PasteMaskExpansionValid := eCacheManual;
    End;
    Pad.SetState_Cache := Cache;
    Pad.EndModify;
End;

Procedure AddPasteFill(Comp : IPCB_LibComponent; Xa, Ya, Xb, Yb : Double);
Var
    Fill : IPCB_Fill;
Begin
    Fill := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
    Fill.X1Location := X0(Xa);
    Fill.Y1Location := Y0(Ya);
    Fill.X2Location := X0(Xb);
    Fill.Y2Location := Y0(Yb);
    Fill.Rotation   := 0;
    Fill.Layer      := eTopPaste;
    AddToComp(Comp, Fill);
End;

Procedure AddLine(Comp : IPCB_LibComponent; Xa, Ya, Xb, Yb, W : Double; Lyr : TLayer);
Var
    Track : IPCB_Track;
Begin
    Track := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
    Track.X1    := X0(Xa);
    Track.Y1    := Y0(Ya);
    Track.X2    := X0(Xb);
    Track.Y2    := Y0(Yb);
    Track.Width := MMsToCoord(W);
    Track.Layer := Lyr;
    AddToComp(Comp, Track);
End;

{ A filled dot is an arc whose line width equals twice its radius. }
Procedure AddCircle(Comp : IPCB_LibComponent; Xc, Yc, Radius, W : Double; Lyr : TLayer);
Var
    Arc : IPCB_Arc;
Begin
    Arc := PCBServer.PCBObjectFactory(eArcObject, eNoDimension, eCreate_Default);
    Arc.XCenter    := X0(Xc);
    Arc.YCenter    := Y0(Yc);
    Arc.Radius     := MMsToCoord(Radius);
    Arc.LineWidth  := MMsToCoord(W);
    Arc.StartAngle := 0;
    Arc.EndAngle   := 360;
    Arc.Layer      := Lyr;
    AddToComp(Comp, Arc);
End;

Function FootprintExists(Lib : IPCB_Library; FpName : String) : Boolean;
Var
    It : IPCB_LibraryIterator;
    C  : IPCB_LibComponent;
Begin
    Result := False;
    It := Lib.LibraryIterator_Create;
    It.SetState_FilterAll;
    C := It.FirstPCBObject;
    While C <> Nil Do
    Begin
        If C.Name = FpName Then Result := True;
        C := It.NextPCBObject;
    End;
    Lib.LibraryIterator_Destroy(It);
End;

Function PrimitiveCount(C : IPCB_LibComponent) : Integer;
Var
    GIt  : IPCB_GroupIterator;
    Prim : IPCB_Primitive;
Begin
    Result := 0;
    GIt := C.GroupIterator_Create;
    GIt.AddFilter_ObjectSet(AllObjects);
    Prim := GIt.FirstPCBObject;
    While Prim <> Nil Do
    Begin
        Result := Result + 1;
        Prim := GIt.NextPCBObject;
    End;
    C.GroupIterator_Destroy(GIt);
End;

Function FindEmptyFootprint(Lib : IPCB_Library; KeepName : String) : IPCB_LibComponent;
Var
    It : IPCB_LibraryIterator;
    C  : IPCB_LibComponent;
Begin
    Result := Nil;
    It := Lib.LibraryIterator_Create;
    It.SetState_FilterAll;
    C := It.FirstPCBObject;
    While C <> Nil Do
    Begin
        If C.Name <> KeepName Then
            If PrimitiveCount(C) = 0 Then
                If Result = Nil Then Result := C;
        C := It.NextPCBObject;
    End;
    Lib.LibraryIterator_Destroy(It);
End;

Function RemoveEmptyFootprintsFrom(Lib : IPCB_Library; KeepName : String) : Integer;
Var
    C : IPCB_LibComponent;
Begin
    { A new workspace footprint document starts with an empty default footprint.
      The workspace accepts only one footprint per document, so delete the empty ones
      (see altium_pitfalls.md item 17). Footprints with any primitives are kept. }
    Result := 0;
    C := FindEmptyFootprint(Lib, KeepName);
    While C <> Nil Do
    Begin
        Lib.RemoveComponent(C);
        Result := Result + 1;
        C := FindEmptyFootprint(Lib, KeepName);
    End;
End;

Procedure RemoveEmptyFootprints;
Var
    N : Integer;
Begin
    { Run from File > Run Script with the footprint document as the active tab. }
    If PCBServer = Nil Then Exit;
    FpLib := PCBServer.GetCurrentPCBLibrary;
    If FpLib = Nil Then
    Begin
        ShowMessage('No PCB Library is active. Click on the footprint tab, then run RemoveEmptyFootprints.');
        Exit;
    End;
    If Not FootprintExists(FpLib, 'SEMCO_IND_2016_0806_H1.0') Then
    Begin
        ShowMessage('SEMCO_IND_2016_0806_H1.0 is not in this library, so nothing was removed.');
        Exit;
    End;
    N := RemoveEmptyFootprintsFrom(FpLib, 'SEMCO_IND_2016_0806_H1.0');
    FpLib.Board.ViewManager_FullUpdate;
    ShowMessage('Removed ' + IntToStr(N) + ' empty footprint(s). Save the footprint, then save the component again.');
End;

Procedure CreateFootprint;
Var
    Comp : IPCB_LibComponent;
Begin
    { Run from File > Run Script with the PcbLib as the active tab, not from the script editor.
      DelphiScript evaluates both sides of And/Or, so each nil check is its own If. }
    If PCBServer = Nil Then Exit;
    FpLib := PCBServer.GetCurrentPCBLibrary;
    If FpLib = Nil Then
    Begin
        ShowMessage('No PCB Library is active. Click on the PcbLib tab, then run CreateFootprint from File > Run Script.');
        Exit;
    End;
    If FpLib.Board = Nil Then
    Begin
        ShowMessage('The active PCB Library has no board object. Close and reopen the PcbLib, then try again.');
        Exit;
    End;
    If FootprintExists(FpLib, 'SEMCO_IND_2016_0806_H1.0') Then
    Begin
        ShowMessage('The library already has a footprint named SEMCO_IND_2016_0806_H1.0. Delete or rename it first, then run CreateFootprint again.');
        Exit;
    End;

    Step := 'creating the footprint';
    Try
    MaskExpMM := 0;
    SetMask   := 0;
    Comp := PCBServer.CreatePCBLibComp;
    Comp.Name        := 'SEMCO_IND_2016_0806_H1.0';
    Comp.Description := 'Chip power inductor 2.0 x 1.6 mm (2016 metric / 0806), 1.0 mm max height, Samsung CIGT2016 recommended land pattern';
    Comp.Height      := MMsToCoord(1);
    FpLib.RegisterComponent(Comp);

    Step := 'adding pads and outlines';
    PCBServer.PreProcess;
    AddPad(Comp, '1', -0.8, 0, 0.8, 1.8, 0, 0, 0, 0);
    AddPad(Comp, '2', 0.8, 0, 0.8, 1.8, 0, 0, 0, 0);
    AddLine(Comp, -1.32, 1.12, 1.32, 1.12, 0.12, eTopOverlay);
    AddLine(Comp, -1.32, -1.12, 1.32, -1.12, 0.12, eTopOverlay);
    AddLine(Comp, -1, 0.8, 1, 0.8, 0.1, eMechanical13);
    AddLine(Comp, 1, 0.8, 1, -0.8, 0.1, eMechanical13);
    AddLine(Comp, 1, -0.8, -1, -0.8, 0.1, eMechanical13);
    AddLine(Comp, -1, -0.8, -1, 0.8, 0.1, eMechanical13);
    AddLine(Comp, -1.55, 1.2, 1.55, 1.2, 0.05, eMechanical15);
    AddLine(Comp, 1.55, 1.2, 1.55, -1.2, 0.05, eMechanical15);
    AddLine(Comp, 1.55, -1.2, -1.55, -1.2, 0.05, eMechanical15);
    AddLine(Comp, -1.55, -1.2, -1.55, 1.2, 0.05, eMechanical15);
    PCBServer.PostProcess;

    Step := 'removing the empty default footprint';
    RemoveEmptyFootprintsFrom(FpLib, 'SEMCO_IND_2016_0806_H1.0');

    Step := 'refreshing the view';
    FpLib.CurrentComponent := Comp;
    FpLib.Board.ViewManager_FullUpdate;
    Except
        ShowMessage('CreateFootprint stopped while ' + Step + '. Please report this step and the error text.');
        Exit;
    End;
    ShowMessage('Footprint SEMCO_IND_2016_0806_H1.0 created (2 pads). Check it against the datasheet drawing, then save the library.');
End;

{ ---------------------------------------------------------------- symbol }

Procedure AddRect(Comp : ISch_Component; Xa, Ya, Xb, Yb : Integer);
Var
    R : ISch_Rectangle;
Begin
    R := SchServer.SchObjectFactory(eRectangle, eCreate_Default);
    R.Location  := Point(MilsToCoord(Xa), MilsToCoord(Ya));
    R.Corner    := Point(MilsToCoord(Xb), MilsToCoord(Yb));
    R.LineWidth := eSmall;
    R.IsSolid   := True;
    R.AreaColor := $00B0FFFF;
    R.Color     := $00000080;
    R.OwnerPartId          := Comp.CurrentPartID;
    R.OwnerPartDisplayMode := Comp.DisplayMode;
    Comp.AddSchObject(R);
End;

Procedure AddPin(Comp : ISch_Component; Num, PinName : String; X, Y : Integer; Orient : TRotationBy90; EType : TPinElectrical; LenMil : Integer);
Var
    P : ISch_Pin;
Begin
    P := SchServer.SchObjectFactory(ePin, eCreate_Default);
    P.Location    := Point(MilsToCoord(X), MilsToCoord(Y));
    P.Orientation := Orient;
    P.Designator  := Num;
    P.Name        := PinName;
    P.Electrical  := EType;
    P.PinLength   := MilsToCoord(LenMil);
    P.OwnerPartId          := Comp.CurrentPartID;
    P.OwnerPartDisplayMode := Comp.DisplayMode;
    Comp.AddSchObject(P);
End;

{ One loop of the inductor coil: the upper half of a circle. }
Procedure AddCoil(Comp : ISch_Component; Xc, Yc, RadiusMil : Integer);
Var
    A : ISch_Arc;
Begin
    A := SchServer.SchObjectFactory(eArc, eCreate_Default);
    A.Location   := Point(MilsToCoord(Xc), MilsToCoord(Yc));
    A.Radius     := MilsToCoord(RadiusMil);
    A.StartAngle := 0;
    A.EndAngle   := 180;
    A.LineWidth  := eSmall;
    A.Color      := $00FF0000;
    A.OwnerPartId          := Comp.CurrentPartID;
    A.OwnerPartDisplayMode := Comp.DisplayMode;
    Comp.AddSchObject(A);
End;

{ Passive pin with its name and number hidden. }
Procedure AddPassivePin(Comp : ISch_Component; Num, PinName : String; X, Y : Integer; Orient : TRotationBy90; LenMil : Integer);
Var
    P : ISch_Pin;
Begin
    P := SchServer.SchObjectFactory(ePin, eCreate_Default);
    P.Location       := Point(MilsToCoord(X), MilsToCoord(Y));
    P.Orientation    := Orient;
    P.Designator     := Num;
    P.Name           := PinName;
    P.ShowName       := False;
    P.ShowDesignator := False;
    P.Electrical     := eElectricPassive;
    P.PinLength      := MilsToCoord(LenMil);
    P.OwnerPartId          := Comp.CurrentPartID;
    P.OwnerPartDisplayMode := Comp.DisplayMode;
    Comp.AddSchObject(P);
End;

Procedure AddParam(Comp : ISch_Component; PName, PText : String);
Var
    P : ISch_Parameter;
Begin
    P := SchServer.SchObjectFactory(eParameter, eCreate_Default);
    P.Name     := PName;
    P.Text     := PText;
    P.IsHidden := True;
    P.OwnerPartId          := Comp.CurrentPartID;
    P.OwnerPartDisplayMode := Comp.DisplayMode;
    Comp.AddSchObject(P);
End;

Function SchPinCount(C : ISch_Component) : Integer;
Var
    It  : ISch_Iterator;
    Obj : ISch_BasicContainer;
Begin
    Result := 0;
    It := C.SchIterator_Create;
    It.AddFilter_ObjectSet(MkSet(ePin));
    Obj := It.FirstSchObject;
    While Obj <> Nil Do
    Begin
        Result := Result + 1;
        Obj := It.NextSchObject;
    End;
    C.SchIterator_Destroy(It);
End;

Function FindEmptySymbol(Lib : ISch_Lib; KeepRef : String) : ISch_Component;
Var
    It : ISch_Iterator;
    C  : ISch_Component;
Begin
    Result := Nil;
    It := Lib.SchLibIterator_Create;
    It.AddFilter_ObjectSet(MkSet(eSchComponent));
    C := It.FirstSchObject;
    While C <> Nil Do
    Begin
        If C.LibReference <> KeepRef Then
            If SchPinCount(C) = 0 Then
                If Result = Nil Then Result := C;
        C := It.NextSchObject;
    End;
    Lib.SchIterator_Destroy(It);
End;

Function RemoveEmptySymbolsFrom(Lib : ISch_Lib; KeepRef : String) : Integer;
Var
    C : ISch_Component;
Begin
    { A new workspace symbol document starts with an empty default symbol.
      The workspace accepts only one symbol per document, so delete the empty ones
      (see altium_pitfalls.md item 17). Symbols with any pins are kept. }
    Result := 0;
    C := FindEmptySymbol(Lib, KeepRef);
    While C <> Nil Do
    Begin
        Lib.RemoveSchComponent(C);
        Result := Result + 1;
        C := FindEmptySymbol(Lib, KeepRef);
    End;
End;

Procedure RemoveEmptySymbols;
Var
    SchLib : ISch_Lib;
    N      : Integer;
Begin
    { Run from File > Run Script with the symbol document as the active tab. }
    If SchServer = Nil Then Exit;
    SchLib := SchServer.GetCurrentSchDocument;
    If SchLib = Nil Then
    Begin
        ShowMessage('No Schematic Library is active. Click on the symbol tab, then run RemoveEmptySymbols.');
        Exit;
    End;
    If SchLib.ObjectID <> eSchLib Then
    Begin
        ShowMessage('The active document is not a Schematic Library. Click on the symbol tab and try again.');
        Exit;
    End;
    N := RemoveEmptySymbolsFrom(SchLib, 'CIGT201610LH2R2MNE');
    SchLib.GraphicallyInvalidate;
    ShowMessage('Removed ' + IntToStr(N) + ' empty symbol(s). Save the symbol, then save the component again.');
End;

Procedure CreateSymbol;
Var
    SchLib : ISch_Lib;
    Impl   : ISch_Implementation;
Begin
    { Run from File > Run Script with the SchLib as the active tab, not from the script editor.
      DelphiScript evaluates both sides of And/Or, so each nil check is its own If. }
    If SchServer = Nil Then Exit;
    SchLib := SchServer.GetCurrentSchDocument;
    If SchLib = Nil Then
    Begin
        ShowMessage('No Schematic Library is active. Click on the SchLib tab, then run CreateSymbol from File > Run Script.');
        Exit;
    End;
    If SchLib.ObjectID <> eSchLib Then
    Begin
        ShowMessage('The active document is a schematic sheet, not a Schematic Library. Click on the SchLib tab and try again.');
        Exit;
    End;

    Step := 'creating the component';
    Try
    SymComp := SchServer.SchObjectFactory(eSchComponent, eCreate_Default);
    If SymComp = Nil Then Exit;
    { Comment can be nil on a new component, so it is not set here. }
    SymComp.CurrentPartID        := 1;
    SymComp.DisplayMode          := 0;
    SymComp.LibReference         := 'CIGT201610LH2R2MNE';
    SymComp.ComponentDescription := 'Power inductor, 2.2 uH +/-20%, Isat 2.0 A, Irms 1.8 A, DCR 139 mOhm max, 2016 metric (0806)';
    SymComp.Designator.Text      := 'L?';

    Step := 'adding the body and pins';
    AddCoil(SymComp, -150, 0, 50);
    AddCoil(SymComp, -50, 0, 50);
    AddCoil(SymComp, 50, 0, 50);
    AddCoil(SymComp, 150, 0, 50);
    AddPassivePin(SymComp, '1', '1', -200, 0, eRotate180, 100);
    AddPassivePin(SymComp, '2', '2', 200, 0, eRotate0, 100);

    Step := 'adding parameters';
    AddParam(SymComp, 'Manufacturer', 'Samsung Electro-Mechanics');
    AddParam(SymComp, 'Manufacturer Part Number', 'CIGT201610LH2R2MNE');
    AddParam(SymComp, 'Value', '2.2uH');
    AddParam(SymComp, 'Tolerance', '20%');
    AddParam(SymComp, 'DCR Max', '139 mOhm');
    AddParam(SymComp, 'DCR Typ', '116 mOhm');
    AddParam(SymComp, 'Isat (rated max)', '2.0 A');
    AddParam(SymComp, 'Isat (typ)', '2.3 A');
    AddParam(SymComp, 'Irms (rated max)', '1.8 A');
    AddParam(SymComp, 'Irms (typ)', '2.0 A');
    AddParam(SymComp, 'Voltage Max', '20 V DC');
    AddParam(SymComp, 'Operating Temperature', '-40 to +125 C');
    AddParam(SymComp, 'Package', '2016 metric (0806)');

    Step := 'linking the footprint';
    Impl := SymComp.AddSchImplementation;
    Impl.ClearAllDatafileLinks;
    Impl.Description := 'Footprint';
    Impl.ModelName   := 'SEMCO_IND_2016_0806_H1.0';
    Impl.ModelType   := 'PCBLIB';
    Impl.AddDataFileLink('SEMCO_IND_2016_0806_H1.0', '', 'PCBLIB');
    Impl.IsCurrent   := True;

    Step := 'adding the component to the library';
    SchLib.AddSchComponent(SymComp);
    SchServer.RobotManager.SendMessage(nil, c_BroadCast, SCHM_PrimitiveRegistration, SymComp.I_ObjectAddress);
    Step := 'removing the empty default symbol';
    RemoveEmptySymbolsFrom(SchLib, 'CIGT201610LH2R2MNE');
    SchLib.CurrentSchComponent := SymComp;
    SchLib.GraphicallyInvalidate;
    Except
        ShowMessage('CreateSymbol stopped while ' + Step + '. Please report this step and the error text.');
        Exit;
    End;
    ShowMessage('Symbol CIGT201610LH2R2MNE created (2 pins). Save the library.');
End;
