--雪沓の 跡追うひとつ またひとつ
-- 效果：
-- ①：「踩着雪鞋印 顺着足迹追呀追 一个接一个」以外的卡被送去墓地的场合才能发动。自己墓地最多5张卡里侧除外。那之后，自己的除外状态的里侧的卡7张以上存在的场合，对方尽可能选自身墓地最多5张卡里侧除外。
local s,id,o=GetID()
-- 初始化「踩着雪鞋印 顺着足迹追呀追 一个接一个」的发动效果注册（本卡名以外的卡送去墓地的场合才能发动）
function s.initial_effect(c)
	-- ①：「踩着雪鞋印 顺着足迹追呀追 一个接一个」以外的卡被送去墓地的场合才能发动。自己墓地最多5张卡里侧除外。那之后，自己的除外状态的里侧的卡7张以上存在的场合，对方尽可能选自身墓地最多5张卡里侧除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义触发卡片过滤函数：排除卡名等同于本卡id的卡片
function s.cfilter(c)
	return not c:IsCode(id)
end
-- 定义发动条件函数：检查送去墓地的卡片组eg中是否存在至少1张本卡名以外的卡
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil)
end
-- 定义目标函数：检查发动时自己墓地是否有可里侧除外的卡，并登记CATEGORY_REMOVE操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件chk==0时，判断自己墓地是否存在至少1张可被tp里侧除外的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,nil,tp,POS_FACEDOWN) end
	-- 获取自己墓地全部可被tp里侧除外的卡片组g，用于填写操作信息
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,nil,tp,POS_FACEDOWN)
	-- 登记当前连锁的除外操作信息（预期至少除外1张）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 定义效果处理函数：自己墓地选1-5张里侧除外，若自身里侧除外达7张以上则对方尽可能选自身墓地最多5张里侧除外（存在两处真实缺陷：第39行Hint错发给tp而非1-tp；第37与40行Card.IsAbleToRemove漏传玩家参数，把POS_FACEDOWN(8)误作player传入）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家tp发送选择提示信息：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己墓地选择1至5张可里侧除外的卡
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,5,nil,tp,POS_FACEDOWN)
	if g:GetCount()>0 then
		-- 对玩家tp选择的墓地卡片组g显示被选动画提示
		Duel.HintSelection(g)
		-- 将玩家tp选择的卡片组g以里侧表示作为效果除外，并确认实际除外数量不为0
		if Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)~=0
			-- 检查自己除外区域是否存在至少7张里侧表示的卡
			and Duel.GetMatchingGroupCount(Card.IsFacedown,tp,LOCATION_REMOVED,0,nil)>=7
			-- 检查对方墓地是否存在至少1张可被tp里侧除外的卡
			and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil,tp,POS_FACEDOWN) then
			-- 插入Duel.BreakEffect()，使己方墓地除外与后续对方墓地除外视为不同时处理
			Duel.BreakEffect()
			-- 【真实缺陷】统计对方墓地可里侧除外的卡片数量；此处Card.IsAbleToRemove漏传玩家参数，把POS_FACEDOWN(数值8)误当作player传入（ocgcore/libcard.cpp:2476），使pos退化为默认POS_FACEUP，且effect::is_target_player(8)（effect.cpp:546）在非绝对目标且o_range~=0时恒为true，导致EFFECT_CANNOT_REMOVE判定失真；应补齐玩家参数（如tp,POS_FACEDOWN或按裁定核实为1-tp,POS_FACEDOWN）
			local ct=Duel.GetMatchingGroupCount(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,nil,POS_FACEDOWN)
			if ct>5 then ct=5 end
			-- 【真实缺陷 / YGO126】Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)将“请选择要除外的卡”提示发送给了tp，但紧随其后的Duel.SelectMatchingCard由对立玩家1-tp操作，导致提示发给了错误的客户端；应改为Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			-- 【真实缺陷】让对方玩家1-tp从自身墓地选择恰好ct张可里侧除外的卡；同第37行，Card.IsAbleToRemove漏传玩家参数而误将POS_FACEDOWN(8)当作player传入，使pos退化为POS_FACEUP且EFFECT_CANNOT_REMOVE判定失真；应补齐玩家参数
			local rg=Duel.SelectMatchingCard(1-tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,ct,ct,nil,POS_FACEDOWN)
			if rg:GetCount()>0 then
				-- 对对方选择的墓地卡片组rg显示被选动画提示
				Duel.HintSelection(rg)
				-- 将对方选择的卡片组rg以里侧表示作为效果除外
				Duel.Remove(rg,POS_FACEDOWN,REASON_EFFECT)
			end
		end
	end
end
