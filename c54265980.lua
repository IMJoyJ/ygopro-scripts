--終刻竜機Ⅶ－エララ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合或者被效果破坏的场合才能发动。从卡组把1张「终刻」魔法·陷阱卡在自己场上盖放。
-- ②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。
local s,id,o=GetID()
-- 初始化卡片效果：注册①召唤·特召·被效果破坏时从卡组盖放「终刻」魔陷的效果（e1-e3），以及②自由时点当作超量召唤从额外卡组特召并把自身及装备卡作为超量素材的效果（e4）。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合能使用1次。①：这张卡召唤·特殊召唤的场合或者被效果破坏的场合才能发动。从卡组把1张「终刻」魔法·陷阱卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.setcon)
	c:RegisterEffect(e3)
	-- 这个卡名的②的效果1回合能使用1次。②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。（注：缺少 SetMaterial 清理旧素材，见第78行）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"超量召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.xyzcon)
	e4:SetTarget(s.xyztg)
	e4:SetOperation(s.xyzop)
	c:RegisterEffect(e4)
end
-- 被破坏触发的发动条件函数：校验这张卡是否因效果破坏（REASON_EFFECT）。
function s.setcon(e,tp,eg,ep,ev,re,r,rp,chk)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 定义盖放卡过滤函数：筛选卡名包含「终刻」（0x1d2）、属于魔法或陷阱卡且当前可以盖放的卡。
function s.setfilter(c)
	return c:IsSetCard(0x1d2) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- ①效果的目标函数：检查自己卡组中是否存在至少1张满足条件的「终刻」魔法·陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己卡组是否存在可盖放的「终刻」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ①效果的处理函数：提示己方从卡组选择1张「终刻」魔法·陷阱卡并盖放到自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择要盖放卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让己方从卡组选择1张可盖放的「终刻」魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的魔法·陷阱卡盖放到自己场上。
		Duel.SSet(tp,tc)
	end
end
-- ②效果的发动条件函数：检查这张卡是否有装备卡，且所有装备卡都可以成为超量素材。
function s.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetEquipGroup()
	-- 校验装备卡组数量大于0，且不存在不能作为超量素材（aux.NOT(Card.IsCanOverlay)）的装备卡。
	return g:GetCount()>0 and not g:IsExists(aux.NOT(Card.IsCanOverlay),1,nil)
end
-- ②效果的额外卡组怪兽过滤函数：筛选机械族·风属性、阶级等于lv、可当作超量召唤从额外卡组特召且有可用额外怪兽区格子的超量怪兽。
function s.spfilter(c,e,tp,lv)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRank(lv) and c:IsAllTypes(TYPE_XYZ+TYPE_MONSTER)
		-- 检查该怪兽能否以超量召唤方式被本效果特殊召唤，以及自己场上是否有可供其从额外卡组出场的区域。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果的目标函数：检查自身可成为超量素材、满足必须作为超量素材的效果限制，且额外卡组存在对应阶级的机械族·风属性超量怪兽。
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanOverlay()
		-- 通过 aux.MustMaterialCheck 检查是否存在受到 EFFECT_MUST_BE_XMATERIAL 限制影响而必须成为超量素材的卡。
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL)
		-- 检查额外卡组是否存在至少1只阶级等于这张卡等级的机械族·风属性超量怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetLevel()) end
	-- 设置特殊召唤操作信息：目标为额外卡组中1只不确定的怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 向对方玩家提示己方发动了哪一个效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果的处理函数：重新校验自身关联、表侧表示及素材限制后，从额外卡组选择符合条件的超量怪兽当作超量召唤特殊召唤，再把自身及装备卡全部叠放作为其超量素材。
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or c:IsFacedown() then return end
	-- 处理时再次检查是否满足 EFFECT_MUST_BE_XMATERIAL 的素材限制，不满足则终止处理。
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	-- 向己方玩家发送选择要特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从额外卡组选择1只阶级与这张卡当前等级相同的机械族·风属性超量怪兽。
	local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c:GetLevel())
	local sc=sg:GetFirst()
	-- [真实缺陷 / YGO395] 已核对 ocgcore/operations.cpp:3406-3419：Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,...) 不会自动清空 sc->material_cards。此处直接特召而未调用 sc:SetMaterial(nil)（或在特召前将自身与装备卡组成素材组调用 sc:SetMaterial(g)），若 sc 曾被正规超量召唤并回到额外卡组，其 GetMaterial() 将残留旧素材，且特召完成时会误触发旧素材的 EVENT_BE_MATERIAL。应在特召前补充 sc:SetMaterial(nil)（或按正规超量素材语义设置 g 后再特召/叠放）。
	if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)~=0 then
		sc:CompleteProcedure()
		local g=c:GetEquipGroup()
		g:AddCard(c)
		-- 将这张卡以及这张卡的装备卡全部叠放作为特殊召唤的超量怪兽sc的超量素材。
		Duel.Overlay(sc,g)
	end
end
