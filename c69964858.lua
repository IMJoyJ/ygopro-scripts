--ウィッチクラフト・ピューピルズ
-- 效果：
-- 「魔女术」怪兽＋魔法师族怪兽
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段以及战斗阶段，可以从以下效果选择1个发动。
-- ●从卡组把1张「魔女术」魔法卡加入手卡。
-- ●把手卡1张「魔女术」通常·速攻魔法卡给对方观看才能发动。那张魔法卡发动时的效果适用。
-- ②：自己结束阶段才能发动。自己的除外状态的1张「魔女术」卡回到墓地。
local s,id,o=GetID()
-- 初始化魔女术学童组合的效果：设置苏生限制、指定融合素材并注册①②效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合素材为「魔女术」怪兽1只＋魔法师族怪兽1只（可使用简易融合等代替素材规则flag=true）。
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x128),s.matfilter,true)
	-- 「①：自己·对方的主要阶段以及战斗阶段，可以从以下效果选择1个发动。●从卡组把1张「魔女术」魔法卡加入手卡。●把手卡1张「魔女术」通常·速攻魔法卡给对方观看才能发动。那张魔法卡发动时的效果适用。」（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.cecon)
	e1:SetCost(s.cecost)
	e1:SetTarget(s.cetg)
	e1:SetOperation(s.ceop)
	c:RegisterEffect(e1)
	-- 「②：自己结束阶段才能发动。自己的除外状态的1张「魔女术」卡回到墓地。」（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回到墓地"
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
end
-- 融合素材过滤函数：判定卡片是否为魔法师族。
function s.matfilter(c)
	return c:IsRace(RACE_SPELLCASTER)
end
-- ①效果的发动条件：仅在主要阶段或战斗阶段可以发动。
function s.cecon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段（1或2）或战斗阶段。
	return Duel.IsMainPhase() or Duel.IsBattlePhase()
end
-- 检索选项过滤函数：判定是否为可加入手卡的「魔女术」魔法卡。
function s.thfilter(c)
	return c:IsSetCard(0x128) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 复制选项过滤函数：判定是否为手卡中未公开的「魔女术」通常或速攻魔法卡，且存在满足发动条件的效果。
function s.cpfilter(c)
	return c:IsSetCard(0x128) and (c:GetType()==TYPE_SPELL or c:IsType(TYPE_QUICKPLAY)) and not c:IsPublic()
		and c:CheckActivateEffect(true,true,false)~=nil
end
-- ①效果的代价处理：检测并让玩家从检索或复制效果中选择1项，选择复制时公开手卡中1张满足条件的魔法卡并记录。
function s.cecost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在可检索的「魔女术」魔法卡。
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	-- 检查手卡中是否存在可展示并适用发动时效果的「魔女术」通常或速攻魔法卡。
	local b2=Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_HAND,0,1,nil)
	if chk==0 then return b1 or b2 end
	-- 弹出选项让控制者从当前可用的两个选项中选择1个（1为检索，2为复制效果）。
	local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1},  --"检索效果"
			{b2,aux.Stringid(id,3),2})  --"复制效果"
	e:SetLabel(op)
	if op==2 then
		-- 设置选择提示信息为「请选择给对方确认的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		-- 从自己手卡中选择1张满足复制条件的「魔女术」通常或速攻魔法卡。
		local g=Duel.SelectMatchingCard(tp,s.cpfilter,tp,LOCATION_HAND,0,1,1,nil)
		-- 将所选魔法卡展示给对方确认。
		Duel.ConfirmCards(1-tp,g)
		e:SetLabelObject(g:GetFirst())
		-- 洗切自己的手卡。
		Duel.ShuffleHand(tp)
	end
end
-- ①效果的目标处理：发动前检测是否满足任一选项；结算选1时设置检索操作信息，选2时调用被公开魔法卡的目标函数并同步取对象属性、清除原效果操作信息。
function s.cetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查手卡是否存在可复制的「魔女术」魔法卡，或卡组中是否存在可检索的「魔女术」魔法卡。
		return Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_HAND,0,1,nil) or Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
	local cpel=0
	local op=e:GetLabel()
	if op==1 then
		e:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
		-- 向引擎登记操作信息：预计从自己卡组把1张卡加入手卡。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	elseif op==2 then
		local te,ceg,cep,cev,cre,cr,crp=e:GetLabelObject():CheckActivateEffect(true,true,false)
		-- 清除当前连锁已记录的对象卡，以便重新应用所选魔法卡的目标选择。
		Duel.ClearTargetCard()
		local tg=te:GetTarget()
		if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
		cpel=e:GetLabel()
		te:SetLabelObject(e:GetLabelObject())
		e:SetProperty(te:GetProperty()&EFFECT_FLAG_CARD_TARGET)
		e:SetLabelObject(te)
		e:SetCategory(0)
		-- 清除当前连锁的OperationInfo，避免复制效果时触发不相关的检索响应检测。
		Duel.ClearOperationInfo(0)
	end
	e:SetLabel(cpel,op)
end
-- ①效果的处理函数：选1时从卡组把1张「魔女术」魔法卡加入手卡并给对方确认；选2时执行所记录魔法卡的发动时效果处理。
function s.ceop(e,tp,eg,ep,ev,re,r,rp)
	local cpel,op=e:GetLabel()
	if op==1 then
		-- 设置选择提示信息为「请选择要加入手牌的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组中选择1张可加入手卡的「魔女术」魔法卡。
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将所选卡片以效果原因加入持有者手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 将加入手卡的卡片展示给对方确认。
			Duel.ConfirmCards(1-tp,g)
		end
	elseif op==2 then
		local te=e:GetLabelObject()
		if not te then return end
		e:SetLabelObject(te:GetLabelObject())
		local ope=te:GetOperation()
		e:SetLabel(cpel)
		if ope then ope(e,tp,eg,ep,ev,re,r,rp) end
	end
end
-- ②效果的发动条件：仅在自己的回合可以发动。
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己。
	return Duel.GetTurnPlayer()==tp
end
-- ②效果过滤函数：判定是否为自己除外状态（表侧表示）且可以回到墓地的「魔女术」卡。
function s.tgfilter(c)
	return c:IsSetCard(0x128) and c:IsAbleToGrave() and c:IsFaceup()
end
-- ②效果的目标处理：检测自己除外区是否存在满足条件的「魔女术」卡（注：形参中多写了不取对象用不到的chkc，无实际副作用）。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查自己除外区是否存在至少1张表侧表示且可回到墓地的「魔女术」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_REMOVED,0,1,nil) end
end
-- ②效果的处理函数：选择自己除外状态的1张「魔女术」卡回到墓地。（缺陷：第120行if g:GetCount() then存在LUA108错误，Lua中0为真，空组也会进入送墓分支，应改为g:GetCount()>0）
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 设置选择提示信息为「请选择要送去墓地的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己除外区选择1张满足条件的「魔女术」卡。
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	-- 【真实缺陷/LUA108】Group.GetCount()返回数值类型，Lua中数字0也为真值（仅false和nil为假），因此该条件恒为真；即使处理时除外区已无可选卡导致g为空组，仍会进入分支调用Duel.SendtoGrave（虽对空组通常无实际操作但判断失效），应改为if g:GetCount()>0 then或if #g>0 then。
	if g:GetCount() then
		-- 将所选的除外状态的卡以效果返回（REASON_EFFECT+REASON_RETURN）送回墓地。
		Duel.SendtoGrave(g,REASON_EFFECT+REASON_RETURN)
	end
end
