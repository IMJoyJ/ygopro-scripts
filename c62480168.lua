--アマゾネスの秘湯
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「亚马逊」怪兽加入手卡或选1只「亚马逊」灵摆怪兽在自己的灵摆区域放置。
-- ②：自己场上有「亚马逊」怪兽卡存在，自己受到战斗伤害时才能发动。自己基本分回复受到的伤害的数值。
function c62480168.initial_effect(c)
	-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「亚马逊」怪兽加入手卡或选1只「亚马逊」灵摆怪兽在自己的灵摆区域放置。（【真实脚本缺陷 / YGO382】filter 与 b2 均缺少 not c:IsForbidden() 校验。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(c62480168.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己场上有「亚马逊」怪兽卡存在，自己受到战斗伤害时才能发动。自己基本分回复受到的伤害的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,62480168)
	e2:SetCondition(c62480168.rccon)
	e2:SetTarget(c62480168.rctg)
	e2:SetOperation(c62480168.rcop)
	c:RegisterEffect(e2)
end
-- 定义卡组筛选函数 c62480168.filter：检查卡片是否为「亚马逊」字段（0x4）怪兽，且可加入手卡或（在灵摆区域有空位时）为灵摆怪兽；【真实脚本缺陷 / YGO382】灵摆放置分支缺少 not c:IsForbidden() 校验。
function c62480168.filter(c,tp,pcon)
	return c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER) and (c:IsAbleToHand() or c:IsType(TYPE_PENDULUM) and pcon)
end
-- 定义效果①的处理函数 c62480168.activate：在卡发动时询问是否从卡组选1只「亚马逊」怪兽，根据是否可加手与是否可置入灵摆区让玩家选择对应处理。
function c62480168.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己的左右灵摆区域（seq 0 或 1）是否至少有一格空闲。
	local pcon=Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)
	-- 从自己卡组获取所有满足 filter 条件的「亚马逊」怪兽卡片组。
	local g=Duel.GetMatchingGroup(c62480168.filter,tp,LOCATION_DECK,0,nil,tp,pcon)
	-- 若卡组存在可选怪兽，则询问玩家是否从卡组选卡执行效果①。
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(62480168,0)) then  --"是否从卡组选卡？"
		-- 向自己发送选择要操作的卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		local sc=g:Select(tp,1,1,nil):GetFirst()
		if sc then
			local b1=sc:IsAbleToHand()
			local b2=sc:IsType(TYPE_PENDULUM) and pcon
			local s=0
			if b1 and not b2 then
				-- 仅可加入手卡时，显示「加入手卡」选项并令 s=0。
				s=Duel.SelectOption(tp,aux.Stringid(62480168,1))  --"加入手卡"
			end
			if not b1 and b2 then
				-- 仅可放置到灵摆区域时，显示「在灵摆区域放置」选项并令 s=1。
				s=Duel.SelectOption(tp,aux.Stringid(62480168,2))+1  --"在灵摆区域放置"
			end
			if b1 and b2 then
				-- 两项操作都可行时，让玩家在「加入手卡」（s=0）与「在灵摆区域放置」（s=1）之间选择。
				s=Duel.SelectOption(tp,aux.Stringid(62480168,1),aux.Stringid(62480168,2))  --"加入手卡/在灵摆区域放置"
			end
			if s==0 then
				-- 将选中的「亚马逊」怪兽以效果加入自己的手卡。
				Duel.SendtoHand(sc,nil,REASON_EFFECT)
				-- 向对方展示加入手卡的那张怪兽。
				Duel.ConfirmCards(1-tp,sc)
			end
			if s==1 then
				-- 将选中的「亚马逊」灵摆怪兽表侧表示放置到自己的灵摆区域。【真实脚本缺陷 / YGO382】卡组（场外）卡经 Duel.MoveToField 置入灵摆区前，filter 与 b2 均缺少 not c:IsForbidden()（或 IsCanBePlacedOnField）校验；由于 ocgcore 的 MoveToField 不检查 STATUS_FORBIDDEN，当「禁止令」等效果宣言该灵摆怪兽时仍会违规将其置入灵摆区。应在 filter 与 b2 中补充 not c:IsForbidden() 。
				Duel.MoveToField(sc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
			end
		end
	end
end
-- 定义场上条件筛选函数 c62480168.cfilter：检查自己场上的表侧表示卡片是否为「亚马逊」字段且原本类型为怪兽（包含灵摆区或魔陷区当作永续魔陷的怪兽卡）。
function c62480168.cfilter(c)
	return c:IsSetCard(0x4) and c:IsFaceup() and c:GetOriginalType()&TYPE_MONSTER~=0
end
-- 定义效果②的发动条件 c62480168.rccon：受到战斗伤害的玩家是自己（ep==tp），且自己场上存在至少1张满足 cfilter 的「亚马逊」怪兽卡。
function c62480168.rccon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查受伤玩家是否为自己，以及自己场上是否存在表侧表示的「亚马逊」怪兽卡。
	return ep==tp and Duel.IsExistingMatchingCard(c62480168.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- 定义效果②的发动检查函数 c62480168.rctg：chk==0 返回 true，并设置回复基本分数值为本次所受战斗伤害 ev 的操作信息。
function c62480168.rctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：声明将使自己回复 ev 点基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,ev)
end
-- 定义效果②的处理函数 c62480168.rcop：使自己基本分回复等同于所受战斗伤害 ev 的数值。
function c62480168.rcop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果使自己回复 ev 点基本分。
	Duel.Recover(tp,ev,REASON_EFFECT)
end
