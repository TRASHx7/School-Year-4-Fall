{ ==========================================================================
  Macronix MX25R6435F (22-ball WLCSP, 0.395 mm height, BF): Altium footprint and schematic symbol
  Generated from: MX25R6435F data sheet PM2138 Rev. 1.6: pin configuration (page 8), ordering information (pages 77-78), package outline (page 84). Body outline 2.0 x 3.5 mm is scaled from the page 84 drawing, NOT a published dimension
  Generated on:   2026-12-21

  HOW TO USE (Altium Designer)
  1. Open or create a PCB Library (File > New > Library > PCB Library). Click its
     tab so it is the active document, then File > Run Script > Browse > From file,
     pick MX25R6435FBFIL0.PrjScr and run CreateFootprint.
  2. Open or create a Schematic Library, click its tab, then File > Run Script and
     run CreateSymbol.
  Do not use the Run button in the script editor: the script itself is then the
  active document and the library is not found.
  If you edit this file after Altium has loaded it, Altium keeps running the old
  copy: close the script project in Altium first, or load a renamed copy.
  3. Save both libraries. The symbol links to footprint 'MXIC_WLCSP22_3-2-3_P0.4_BF', so keep the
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
    If Not FootprintExists(FpLib, 'MXIC_WLCSP22_3-2-3_P0.4_BF') Then
    Begin
        ShowMessage('MXIC_WLCSP22_3-2-3_P0.4_BF is not in this library, so nothing was removed.');
        Exit;
    End;
    N := RemoveEmptyFootprintsFrom(FpLib, 'MXIC_WLCSP22_3-2-3_P0.4_BF');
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
    If FootprintExists(FpLib, 'MXIC_WLCSP22_3-2-3_P0.4_BF') Then
    Begin
        ShowMessage('The library already has a footprint named MXIC_WLCSP22_3-2-3_P0.4_BF. Delete or rename it first, then run CreateFootprint again.');
        Exit;
    End;

    Step := 'creating the footprint';
    Try
    MaskExpMM := 0.05;
    SetMask   := 1;
    Comp := PCBServer.CreatePCBLibComp;
    Comp.Name        := 'MXIC_WLCSP22_3-2-3_P0.4_BF';
    Comp.Description := '22-ball WLCSP (3-2-3 array), 0.4 mm pitch, 0.21 mm balls, 0.395 mm max height, 0.17 mm NSMD pads. Body outline 2.0 x 3.5 mm scaled from drawing, confirm with Macronix';
    Comp.Height      := MMsToCoord(0.395);
    FpLib.RegisterComponent(Comp);

    Step := 'adding pads and outlines';
    PCBServer.PreProcess;
    AddPad(Comp, 'A2', -0.35, 1.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'A4', 0.35, 1.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'B1', -0.7, 1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'B3', 0, 1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'B5', 0.7, 1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'C1', -0.7, 0.6, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'C5', 0.7, 0.6, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'D2', -0.35, 0.4, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'D4', 0.35, 0.4, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'E3', 0, 0.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'F2', -0.35, 0, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'F4', 0.35, 0, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'G3', 0, -0.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'H2', -0.35, -0.4, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'H4', 0.35, -0.4, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'J1', -0.7, -0.6, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'J5', 0.7, -0.6, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'K1', -0.7, -1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'K3', 0, -1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'K5', 0.7, -1, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'L2', -0.35, -1.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPad(Comp, 'L4', 0.35, -1.2, 0.17, 0.17, 1, 0, 0, 1);
    AddPasteFill(Comp, -0.46, 1.09, -0.24, 1.31);
    AddPasteFill(Comp, 0.24, 1.09, 0.46, 1.31);
    AddPasteFill(Comp, -0.81, 0.89, -0.59, 1.11);
    AddPasteFill(Comp, -0.11, 0.89, 0.11, 1.11);
    AddPasteFill(Comp, 0.59, 0.89, 0.81, 1.11);
    AddPasteFill(Comp, -0.81, 0.49, -0.59, 0.71);
    AddPasteFill(Comp, 0.59, 0.49, 0.81, 0.71);
    AddPasteFill(Comp, -0.46, 0.29, -0.24, 0.51);
    AddPasteFill(Comp, 0.24, 0.29, 0.46, 0.51);
    AddPasteFill(Comp, -0.11, 0.09, 0.11, 0.31);
    AddPasteFill(Comp, -0.46, -0.11, -0.24, 0.11);
    AddPasteFill(Comp, 0.24, -0.11, 0.46, 0.11);
    AddPasteFill(Comp, -0.11, -0.31, 0.11, -0.09);
    AddPasteFill(Comp, -0.46, -0.51, -0.24, -0.29);
    AddPasteFill(Comp, 0.24, -0.51, 0.46, -0.29);
    AddPasteFill(Comp, -0.81, -0.71, -0.59, -0.49);
    AddPasteFill(Comp, 0.59, -0.71, 0.81, -0.49);
    AddPasteFill(Comp, -0.81, -1.11, -0.59, -0.89);
    AddPasteFill(Comp, -0.11, -1.11, 0.11, -0.89);
    AddPasteFill(Comp, 0.59, -1.11, 0.81, -0.89);
    AddPasteFill(Comp, -0.46, -1.31, -0.24, -1.09);
    AddPasteFill(Comp, 0.24, -1.31, 0.46, -1.09);
    AddLine(Comp, -1.1, 1.85, 1.1, 1.85, 0.12, eTopOverlay);
    AddLine(Comp, -1.1, -1.85, 1.1, -1.85, 0.12, eTopOverlay);
    AddLine(Comp, 1.1, -1.85, 1.1, 1.85, 0.12, eTopOverlay);
    AddLine(Comp, -1.1, -1.85, -1.1, 1.85, 0.12, eTopOverlay);
    AddCircle(Comp, -1.45, 1.6, 0.075, 0.15, eTopOverlay);
    AddLine(Comp, -1, 1.25, -0.5, 1.75, 0.1, eMechanical13);
    AddLine(Comp, -0.5, 1.75, 1, 1.75, 0.1, eMechanical13);
    AddLine(Comp, 1, 1.75, 1, -1.75, 0.1, eMechanical13);
    AddLine(Comp, 1, -1.75, -1, -1.75, 0.1, eMechanical13);
    AddLine(Comp, -1, -1.75, -1, 1.25, 0.1, eMechanical13);
    AddLine(Comp, -1.85, 2, 1.25, 2, 0.05, eMechanical15);
    AddLine(Comp, 1.25, 2, 1.25, -2, 0.05, eMechanical15);
    AddLine(Comp, 1.25, -2, -1.85, -2, 0.05, eMechanical15);
    AddLine(Comp, -1.85, -2, -1.85, 2, 0.05, eMechanical15);
    PCBServer.PostProcess;

    Step := 'removing the empty default footprint';
    RemoveEmptyFootprintsFrom(FpLib, 'MXIC_WLCSP22_3-2-3_P0.4_BF');

    Step := 'refreshing the view';
    FpLib.CurrentComponent := Comp;
    FpLib.Board.ViewManager_FullUpdate;
    Except
        ShowMessage('CreateFootprint stopped while ' + Step + '. Please report this step and the error text.');
        Exit;
    End;
    ShowMessage('Footprint MXIC_WLCSP22_3-2-3_P0.4_BF created (22 pads). Check it against the datasheet drawing, then save the library.');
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
    N := RemoveEmptySymbolsFrom(SchLib, 'MX25R6435FBFIL0');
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
    SymComp.LibReference         := 'MX25R6435FBFIL0';
    SymComp.ComponentDescription := '64 Mbit (8M x 8) serial NOR flash, SPI/Quad I/O, 1.65-3.6 V, ultra low power, RESET# option, WLCSP-22';
    SymComp.Designator.Text      := 'U?';

    Step := 'adding the body and pins';
    AddRect(SymComp, 0, -1800, 1100, 0);
    AddPin(SymComp, 'D4', 'CS#', 0, -300, eRotate180, eElectricInput, 200);
    AddPin(SymComp, 'H2', 'SCLK', 0, -400, eRotate180, eElectricInput, 200);
    AddPin(SymComp, 'G3', 'SI/SIO0', 0, -600, eRotate180, eElectricIO, 200);
    AddPin(SymComp, 'F4', 'SO/SIO1', 0, -700, eRotate180, eElectricIO, 200);
    AddPin(SymComp, 'H4', 'WP#/SIO2', 0, -800, eRotate180, eElectricIO, 200);
    AddPin(SymComp, 'F2', 'RESET#/SIO3', 0, -900, eRotate180, eElectricIO, 200);
    AddPin(SymComp, 'A2', 'NC', 1100, -300, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'A4', 'NC', 1100, -400, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'B1', 'NC', 1100, -500, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'B3', 'NC', 1100, -600, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'B5', 'NC', 1100, -700, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'C1', 'NC', 1100, -800, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'C5', 'NC', 1100, -900, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'J1', 'NC', 1100, -1000, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'J5', 'NC', 1100, -1100, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'K1', 'NC', 1100, -1200, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'K3', 'NC', 1100, -1300, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'K5', 'NC', 1100, -1400, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'L2', 'NC', 1100, -1500, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'L4', 'NC', 1100, -1600, eRotate0, eElectricPassive, 200);
    AddPin(SymComp, 'D2', 'VCC', 600, 0, eRotate90, eElectricPower, 200);
    AddPin(SymComp, 'E3', 'GND', 600, -1800, eRotate270, eElectricPower, 200);

    Step := 'adding parameters';
    AddParam(SymComp, 'Manufacturer', 'Macronix');
    AddParam(SymComp, 'Manufacturer Part Number', 'MX25R6435FBFIL0');
    AddParam(SymComp, 'Package', '22-WLCSP (0.395 mm max height)');
    AddParam(SymComp, 'Datasheet', 'Macronix MX25R6435F, PM2138, Rev. 1.6');

    Step := 'linking the footprint';
    Impl := SymComp.AddSchImplementation;
    Impl.ClearAllDatafileLinks;
    Impl.Description := 'Footprint';
    Impl.ModelName   := 'MXIC_WLCSP22_3-2-3_P0.4_BF';
    Impl.ModelType   := 'PCBLIB';
    Impl.AddDataFileLink('MXIC_WLCSP22_3-2-3_P0.4_BF', '', 'PCBLIB');
    Impl.IsCurrent   := True;

    Step := 'adding the component to the library';
    SchLib.AddSchComponent(SymComp);
    SchServer.RobotManager.SendMessage(nil, c_BroadCast, SCHM_PrimitiveRegistration, SymComp.I_ObjectAddress);
    Step := 'removing the empty default symbol';
    RemoveEmptySymbolsFrom(SchLib, 'MX25R6435FBFIL0');
    SchLib.CurrentSchComponent := SymComp;
    SchLib.GraphicallyInvalidate;
    Except
        ShowMessage('CreateSymbol stopped while ' + Step + '. Please report this step and the error text.');
        Exit;
    End;
    ShowMessage('Symbol MX25R6435FBFIL0 created (22 pins). Save the library.');
End;
