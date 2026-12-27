--ミミグル・フォーク
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以对方场上1只里侧表示怪兽为对象才能发动。对方从以下效果选1个，自己让那个效果适用。
-- ●作为对象的怪兽变成表侧攻击表示或表侧守备表示。
-- ●作为对象的怪兽送去墓地。那之后，这个效果送去墓地的怪兽的持有者抽2张。
-- ②：把墓地的这张卡除外才能发动。从卡组把1张「迷拟宝箱鬼·岔路」加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册卡片发动效果①及墓地起动检索效果②
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以对方场上1只里侧表示怪兽为对象才能发动。对方从以下效果选1个，自己让那个效果适用。●作为对象的怪兽变成表侧攻击表示或表侧守备表示。●作为对象的怪兽送去墓地。那之后，这个效果送去墓地的怪兽的持有者抽2张。（注：e1 漏设 CATEGORY_TOGRAVE 且第36行 chkc 漏限 LOCATION_MZONE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把墓地的这张卡除外才能发动。从卡组把1张「迷拟宝箱鬼·岔路」加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 以把墓地的这张卡除外作为发动代价（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果的对象过滤函数：须为里侧守备表示怪兽，且至少满足「可改变表示形式」或「可送墓且其持有者可抽2张」之一
function s.filter(c)
	local p=c:GetOwner()
	-- 检查怪兽为里侧守备表示，并且选项1（改变表示形式）或选项2（送墓并让持有者抽2张）至少有一个可执行
	return c:IsPosition(POS_FACEDOWN_DEFENSE) and (c:IsCanChangePosition() or (c:IsAbleToGrave() and Duel.IsPlayerCanDraw(p,2)))
end
-- ①效果的对象校验与选取函数：从对方怪兽区选取1只满足条件的里侧守备表示怪兽作为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷(YGO304)】if chkc 校验分支缺少 chkc:IsLocation(LOCATION_MZONE)；在 ocgcore(card.cpp:1429) 中 IsPosition 使用按位与，而 POS_FACEDOWN(0xa) 包含 POS_FACEDOWN_DEFENSE(0x8) 且卡组/额外卡组初始化位置也为 0x8，导致对象转移效果可能非法将对方魔陷区等非怪兽区的里侧卡设为对象
	if chkc then return chkc:IsPosition(POS_FACEDOWN_DEFENSE) and chkc:IsControler(1-tp) end
	-- 发动前检查对方怪兽区是否至少存在1只可成为对象且满足 filter 的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示信息「请选择里侧守备表示的怪兽」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWNDEFENSE)  --"请选择里侧守备表示的怪兽"
	-- 从对方怪兽区选择1只满足 filter 的怪兽并设为本次连锁的对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ①效果的处理函数：由对方在两个可适用分支中选1个，然后由自己执行表示形式变更或送墓后持有者抽2张
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1个对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local p=tc:GetOwner()
	local a=tc:IsCanChangePosition()
	-- 判断第2个选项是否可行：对象怪兽可送去墓地且其持有者 p 可以抽2张卡
	local b=tc:IsAbleToGrave() and Duel.IsPlayerCanDraw(p,2)
	local op=aux.SelectFromOptions(1-tp,{a,aux.Stringid(id,1)},{b,aux.Stringid(id,2)})  --"那只怪兽变成表侧攻击表示或者表侧守备表示/那只怪兽送去墓地，那之后，那持有者抽2张"
	if op==1 then
		local pos1=0
		if not tc:IsPosition(POS_FACEUP_ATTACK) then pos1=pos1+POS_FACEUP_ATTACK end
		if not tc:IsPosition(POS_FACEUP_DEFENSE) then pos1=pos1+POS_FACEUP_DEFENSE end
		-- 由效果发动者（自己 tp）在可选的表侧攻击表示与表侧守备表示中选择1种表示形式
		local pos=Duel.SelectPosition(tp,tc,pos1)
		-- 将对象怪兽改变为所选定的表侧表示形式
		Duel.ChangePosition(tc,pos)
	else
		-- 将对象怪兽以效果原因（REASON_EFFECT）送去墓地；另注【YGO402】e1 的 SetCategory 仅设置了 CATEGORY_POSITION+CATEGORY_DRAW，漏掉了 CATEGORY_TOGRAVE，会导致 IsHasCategory(CATEGORY_TOGRAVE) 类检测漏判
		Duel.SendtoGrave(tc,REASON_EFFECT)
		if tc:IsLocation(LOCATION_GRAVE) then
			-- 插入效果中断点（Duel.BreakEffect），使送去墓地与后续抽卡视为不同时处理
			Duel.BreakEffect()
			-- 令对象怪兽的持有者 p 以效果原因（REASON_EFFECT）抽2张卡
			Duel.Draw(p,2,REASON_EFFECT)
		end
	end
end
-- ②效果的检索过滤函数：须为卡号与本卡相同（「迷拟宝箱鬼·岔路」）且可加入手卡的卡
function s.thfilter(c)
	return c:IsCode(id) and c:IsAbleToHand()
end
-- ②效果的发动条件检测与操作信息申报函数：确认卡组存在同名卡并申报检索信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组是否至少有1张符合 thfilter 条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 申报效果操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组选择1张「迷拟宝箱鬼·岔路」加入手卡并向对方展示确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张符合 thfilter 条件的卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将所选卡片以效果原因加入其持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡片展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
