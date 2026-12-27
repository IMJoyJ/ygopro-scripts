--天威の龍拳聖
-- 效果：
-- 包含连接怪兽的怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡不会被和效果怪兽的战斗破坏。
-- ②：自己场上没有其他的效果怪兽存在的场合才能发动。选最多有自己墓地以及自己场上表侧表示存在的除效果怪兽以外的怪兽数量的对方场上的效果怪兽破坏。
function c23935886.initial_effect(c)
	-- 包含连接怪兽的怪兽2只以上（设置连接召唤手续：至少2只怪兽，且通过 lcheck 检查素材中包含连接怪兽）
	aux.AddLinkProcedure(c,nil,2,nil,c23935886.lcheck)
	c:EnableReviveLimit()
	-- ①：这张卡不会被和效果怪兽的战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(c23935886.indval)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己场上没有其他的效果怪兽存在的场合才能发动。选最多有自己墓地以及自己场上表侧表示存在的除效果怪兽以外的怪兽数量的对方场上的效果怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(23935886,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,23935886)
	e2:SetCondition(c23935886.descon)
	e2:SetTarget(c23935886.destg)
	e2:SetOperation(c23935886.desop)
	c:RegisterEffect(e2)
end
-- 连接素材校验函数：检查素材组 g 中至少包含1只连接怪兽
function c23935886.lcheck(g,lc)
	return g:IsExists(Card.IsLinkType,1,nil,TYPE_LINK)
end
-- 战斗破坏免疫判定：当进行战斗的对方怪兽是效果怪兽时返回 true，使这张卡不会被其战斗破坏
function c23935886.indval(e,c)
	return c:IsType(TYPE_EFFECT)
end
-- 过滤条件：筛选表侧表示的效果怪兽（未限定 LOCATION_MZONE 或 TYPE_MONSTER）
function c23935886.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ②效果的发动条件：检查自己怪兽区不存在除这张卡以外的表侧表示效果怪兽
function c23935886.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区除自身外是否没有其他表侧表示的效果怪兽
	return not Duel.IsExistingMatchingCard(c23935886.filter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 计数过滤条件：筛选墓地中非效果怪兽的怪兽，或自己怪兽区表侧表示的非效果怪兽
function c23935886.ctfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_EFFECT))
		or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and not c:IsType(TYPE_EFFECT))
end
-- ②效果的目标检查与操作信息设置：确认自己场上/墓地至少有1只非效果怪兽且对方怪兽区至少有1只表侧表示效果怪兽，并声明破坏操作信息
function c23935886.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区或墓地存在至少1只符合条件的非效果怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c23935886.ctfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
		-- 发动条件检查：确认对方怪兽区存在至少1只表侧表示的效果怪兽
		and Duel.IsExistingMatchingCard(c23935886.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 取得对方怪兽区所有表侧表示的效果怪兽组成卡片组 g，用于设置操作信息
	local g=Duel.GetMatchingGroup(c23935886.filter,tp,0,LOCATION_MZONE,nil)
	-- 声明本次效果将破坏 g 中的至少1张卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理：统计自己墓地及场上表侧表示非效果怪兽的数量 ct，从对方场上选1至 ct 张表侧表示效果怪兽显示对象提示并破坏
function c23935886.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 统计自己怪兽区及墓地中符合条件的非效果怪兽数量 ct
	local ct=Duel.GetMatchingGroupCount(c23935886.ctfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- [脚本缺陷/YGO359] 查询区域误写为 LOCATION_ONFIELD，与 destg 校验区域及卡文要求的对方怪兽区（LOCATION_MZONE）不一致，且 filter 未限定怪兽卡/怪兽区，可能导致选卡范围越界或与 target 校验不一致；应改为 LOCATION_MZONE，且处理前建议对 ct==0 做空保护。
	local g=Duel.SelectMatchingCard(tp,c23935886.filter,tp,0,LOCATION_ONFIELD,1,ct,nil)
	if g:GetCount()>0 then
		-- 对选中的卡片组 g 显示被选中的提示动画（不取对象效果的选卡表现）
		Duel.HintSelection(g)
		-- 以效果破坏原因（REASON_EFFECT）破坏选中的卡片组 g
		Duel.Destroy(g,REASON_EFFECT)
	end
end
