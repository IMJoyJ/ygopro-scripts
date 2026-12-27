--素早きは三文の徳
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上的怪兽只有衍生物以外的同名怪兽3只的场合才能发动。从卡组把3只同名怪兽加入手卡。这张卡的发动后，直到回合结束时自己不能把这个效果加入手卡的怪兽以及那些同名怪兽通常召唤·特殊召唤，那些怪兽效果不能发动。
function c43994202.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上的怪兽只有衍生物以外的同名怪兽3只的场合才能发动。从卡组把3只同名怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 【真实脚本缺陷·YGO263】卡文明文规定「这个卡名的卡在1回合只能发动1张」，但此处仅写了 e1:SetCountLimit(1,43994202) 而缺少 +EFFECT_COUNT_CODE_OATH；实际影响是当卡片发动被无效时仍会错误计入回合次数限制，导致同回合无法发动第2张；正确写法应为 e1:SetCountLimit(1,43994202+EFFECT_COUNT_CODE_OATH)
	e1:SetCountLimit(1,43994202)
	e1:SetCondition(c43994202.condition)
	e1:SetTarget(c43994202.target)
	e1:SetOperation(c43994202.activate)
	c:RegisterEffect(e1)
end
-- 筛选表侧表示且不是衍生物的怪兽
function c43994202.cfilter(c)
	return c:IsFaceup() and not c:IsType(TYPE_TOKEN)
end
-- 检查发动条件：自己怪兽区域恰好有3只怪兽，且3只均为表侧表示的非衍生物怪兽，同时卡名种类数为1（全部同名）
function c43994202.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域中的全部怪兽组成的卡片组
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	return #g==3 and g:FilterCount(c43994202.cfilter,nil)==3
		and g:GetClassCount(Card.GetCode)==1
end
-- 筛选卡组中可加入手卡的怪兽，且卡组中除自身外还存在至少2张与之同名的可加入手卡怪兽
function c43994202.filter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		-- 检查卡组中除当前候选怪兽外，是否还有至少2张同名且可加入手卡的怪兽
		and Duel.IsExistingMatchingCard(c43994202.filter2,tp,LOCATION_DECK,0,2,c,c:GetCode())
end
-- 筛选卡组中与指定卡号 code 同名且可加入手卡的怪兽
function c43994202.filter2(c,code)
	return c:IsType(TYPE_MONSTER) and c:IsCode(code) and c:IsAbleToHand()
end
-- 发动检查与操作信息登记：确认卡组存在至少一组3只同名怪兽可加入手卡，并登记从卡组检索3张卡的操作信息
function c43994202.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在满足检索条件的3只同名怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c43994202.filter,tp,LOCATION_DECK,0,1,nil,tp) end
	-- 登记从自己卡组将3张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,3,tp,LOCATION_DECK)
end
-- 效果处理：先选1只符合条件的怪兽，再选2只同名怪兽合并加入手卡并给对方确认，随后若本次为卡片发动则施加回合结束前的召唤/特召/发动效果自肃
function c43994202.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示发动方选择要加入手卡的卡（第1只怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足条件的怪兽
	local g1=Duel.SelectMatchingCard(tp,c43994202.filter,tp,LOCATION_DECK,0,1,1,nil,tp)
	if g1:GetCount()<=0 then return end
	-- 提示发动方选择要加入手卡的卡（其余2只同名怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组再选择2只与第1只同名且可加入手卡的怪兽
	local g2=Duel.SelectMatchingCard(tp,c43994202.filter2,tp,LOCATION_DECK,0,2,2,g1,g1:GetFirst():GetCode())
	g1:Merge(g2)
	-- 将3只选中的同名怪兽加入手卡并判断是否成功加入至少1张
	if Duel.SendtoHand(g1,nil,REASON_EFFECT)>0 then
		-- 向对方玩家公开确认加入手卡的3张怪兽
		Duel.ConfirmCards(1-tp,g1)
		if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
		local code=g1:GetFirst():GetCode()
		-- 这张卡的发动后，直到回合结束时自己不能把这个效果加入手卡的怪兽以及那些同名怪兽通常召唤·特殊召唤，那些怪兽效果不能发动。
		local e0=Effect.CreateEffect(e:GetHandler())
		e0:SetType(EFFECT_TYPE_FIELD)
		e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e0:SetCode(EFFECT_CANNOT_ACTIVATE)
		e0:SetTargetRange(1,0)
		e0:SetValue(c43994202.aclimit)
		e0:SetLabel(code)
		e0:SetReset(RESET_PHASE+PHASE_END)
		-- 为发动方注册直到回合结束时的玩家效果：禁止发动所检索怪兽同名卡的怪兽效果
		Duel.RegisterEffect(e0,tp)
		local e1=e0:Clone()
		e1:SetCode(EFFECT_CANNOT_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
		e1:SetTarget(c43994202.splimit)
		e1:SetValue(1)
		-- 为发动方注册直到回合结束时的玩家效果：禁止通常召唤所检索怪兽的同名卡
		Duel.RegisterEffect(e1,tp)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_MSET)
		-- 为发动方注册直到回合结束时的玩家效果：禁止里侧盖放所检索怪兽的同名卡
		Duel.RegisterEffect(e2,tp)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		-- 为发动方注册直到回合结束时的玩家效果：禁止特殊召唤所检索怪兽的同名卡
		Duel.RegisterEffect(e3,tp)
	end
end
-- 判定效果发动限制：被检查效果的发动者卡片卡名等于记录的 code 且为怪兽效果时禁止发动
function c43994202.aclimit(e,re,tp)
	return re:GetHandler():IsCode(e:GetLabel()) and re:IsActiveType(TYPE_MONSTER)
end
-- 判定召唤/盖放/特殊召唤限制：目标怪兽卡名等于记录的 code 时禁止
function c43994202.splimit(e,c,sump,sumtype,sumpos,targetp)
	return c:IsCode(e:GetLabel())
end
