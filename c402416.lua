--魔神火焔砲
-- 效果：
-- ①：原本卡名包含「艾克佐迪亚」的场上1只10星以上的怪兽得到以下效果。
-- ●把基本分支付一半才能发动。双方的魔法与陷阱区域的卡全部破坏。那之后，从手卡·卡组把5只「被封印」怪兽各当作攻击力上升2000的装备魔法卡使用给这张卡装备。这个效果的发动后，直到回合结束时自己不能把这张卡以外的卡的效果发动。
-- ●这张卡向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
local s,id,o=GetID()
-- 初始化卡片效果函数：注册魔法卡发动效果e1，用于为符合条件的怪兽赋予两个效果。
function s.initial_effect(c)
	-- 对应卡片效果原文：①：原本卡名包含「艾克佐迪亚」的场上1只10星以上的怪兽得到以下效果。注册发动效果e1（注意Category设为ATKCHANGE+DEFCHANGE，因赋予的装备效果可提升攻击力）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义目标怪兽过滤函数filter：筛选表侧表示、原本字段包含「艾克佐迪亚」（0xde）、等级10以上且尚未通过本卡赋予过效果（无本卡Flag）的怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsOriginalSetCard(0xde) and c:IsLevelAbove(10) and c:GetFlagEffect(id)==0
end
-- 效果发动检查函数target：确认场上存在满足filter条件的怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查双方场上是否存在至少1只满足filter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
end
-- 效果处理函数activate：不取对象选择场上1只符合条件的怪兽，播放提示动画后赋予其起动破坏装备效果e1、贯穿伤害效果e2（若原本不是效果怪兽则追加效果怪兽类型e3），并打上客户端提示Flag。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送提示信息「请选择表侧表示的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方场上不取对象选择1只原本卡名包含「艾克佐迪亚」的10星以上表侧怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	local c=e:GetHandler()
	local tc=g:GetFirst()
	if tc then
		-- 手动播放所选怪兽g被选择的提示动画。
		Duel.HintSelection(g)
		-- 对应卡片效果原文：●把基本分支付一半才能发动。双方的魔法与陷阱区域的卡全部破坏。那之后，从手卡·卡组把5只「被封印」怪兽各当作攻击力上升2000的装备魔法卡使用给这张卡装备。这个效果的发动后，直到回合结束时自己不能把这张卡以外的卡的效果发动。为所选怪兽赋予起动效果e1。
		local e1=Effect.CreateEffect(tc)
		e1:SetDescription(aux.Stringid(id,1))  --"破坏场上的魔法·陷阱卡并装备「被封印」怪兽"
		e1:SetCategory(CATEGORY_DESTROY)
		e1:SetType(EFFECT_TYPE_IGNITION)
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCost(s.descost)
		e1:SetTarget(s.destg)
		e1:SetOperation(s.desop)
		tc:RegisterEffect(e1)
		-- 对应卡片效果原文：●这张卡向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。为所选怪兽赋予贯穿伤害效果e2。
		local e2=Effect.CreateEffect(tc)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_PIERCE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if not tc:IsType(TYPE_EFFECT) then
			-- 若所选怪兽原本不是效果怪兽，则为其赋予效果怪兽类型（TYPE_EFFECT）以符合获得效果的规则表现。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_ADD_TYPE)
			e3:SetValue(TYPE_EFFECT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,0))  --"「魔神火焰炮」效果适用中"
	end
end
-- 定义发动限制判定函数aclimit：禁止己方玩家发动FieldID不等于本怪兽（e:GetLabel()）的卡片效果。
function s.aclimit(e,re,tp)
	local c=re:GetHandler()
	return e:GetLabel()~=c:GetFieldID()
end
-- 被赋予的起动效果的发动代价函数descost：将己方当前基本分支付一半（向下取整）。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 计算当前LP的一半（math.floor取整）并让己方玩家作为代价支付。
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- 定义魔陷区破坏过滤函数desfilter：筛选Sequence<5的卡片（即双方主魔法与陷阱区域0-4的卡，不含场地区域）。
function s.desfilter(c)
	return c:GetSequence()<5
end
-- 定义装备怪兽过滤函数eqfilter：筛选可合法放置于己方魔陷区且未受禁止效果影响的「被封印」（0x40）怪兽。
function s.eqfilter(c,tp)
	return c:IsSetCard(0x40) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp,LOCATION_SZONE) and not c:IsForbidden()
end
-- 被赋予的起动效果的发动检查函数destg：检查双方魔陷区存在至少1张可破坏卡，且己方手卡·卡组存在至少5只可当作装备卡使用的「被封印」怪兽，并登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查双方主魔法与陷阱区域是否存在至少1张卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil)
		-- 检查己方手卡·卡组是否存在至少5只满足eqfilter条件的「被封印」怪兽。
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK+LOCATION_HAND,0,5,nil,tp) end
	-- 获取双方主魔法与陷阱区域所有卡片组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil)
	-- 登记本次破坏效果的操作信息：预计破坏双方主魔陷区的全部卡片sg。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 被赋予的起动效果的处理函数desop：破坏双方主魔陷区的全部卡；若成功破坏且己方主魔陷区已空，则从手卡·卡组选5只「被封印」怪兽装备给自身并各自加攻2000，最后施加本回合不能发动其他卡效果的誓约限制。【缺陷/YGO376】第83行循环调用Duel.Equip未启用is_step=true且循环后未调Duel.EquipComplete()。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取处理时双方主魔法与陷阱区域的全部卡片组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil)
	-- 破坏双方主魔陷区全部卡，且确认实际破坏数量非0并且己方主魔陷区（0-4）现已全部空出。
	if Duel.Destroy(sg,REASON_EFFECT)~=0 and Duel.GetMatchingGroupCount(s.desfilter,tp,LOCATION_SZONE,0,nil)==0 then
		-- 从己方手卡·卡组选择正好5只满足eqfilter条件的「被封印」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_DECK+LOCATION_HAND,0,5,5,nil,tp)
		-- 若已选出要装备的怪兽，则调用Duel.BreakEffect()表示「那之后」的不同时处理。
		if g:GetCount()>0 then Duel.BreakEffect() end
		-- 遍历所选的5只「被封印」怪兽，逐一当作装备魔法卡装备给本怪兽c。
		for tc in aux.Next(g) do
			-- 【缺陷/YGO376】在循环中批量调用Duel.Equip(tp,tc,c)未启用分步模式（第5参数is_step=true），循环结束后也未调用Duel.EquipComplete()；每次循环都会单独触发一次装备完成与状态刷新，而非同一次批量装备处理。应改为Duel.Equip(tp,tc,c,true,true)并在循环后补充Duel.EquipComplete()。
			if Duel.Equip(tp,tc,c) then
				-- 对应卡片效果原文：各当作攻击力上升2000的装备魔法卡使用给这张卡装备。为每只装备的「被封印」怪兽注册仅能装备在本怪兽c上的装备限制效果EFFECT_EQUIP_LIMIT。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetLabelObject(c)
				e1:SetValue(s.eqlimit)
				tc:RegisterEffect(e1)
				-- 对应卡片效果原文：各当作攻击力上升2000的装备魔法卡使用给这张卡装备。为每只装备的「被封印」怪兽注册使装备怪兽攻击力上升2000的装备效果。
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_EQUIP)
				e2:SetCode(EFFECT_UPDATE_ATTACK)
				e2:SetValue(2000)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
		end
	end
	-- 对应卡片效果原文：这个效果的发动后，直到回合结束时自己不能把这张卡以外的卡的效果发动。注册持续到回合结束时的玩家目标发动限制效果e3。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetTargetRange(1,0)
	e3:SetLabel(c:GetFieldID())
	e3:SetValue(s.aclimit)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 向己方玩家注册该发动限制效果e3。
	Duel.RegisterEffect(e3,tp)
end
-- 定义装备限制判定函数eqlimit：仅允许装备在LabelObject记录的怪兽c上。
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
