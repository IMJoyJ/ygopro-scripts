--威迫鉱石－サモナイト
-- 效果：
-- ①：以自己墓地3只怪兽为对象才能发动。自己从那3只之中选1只。那之后，对方从以下效果选1个，自己让那个效果适用。
-- ●选的怪兽特殊召唤。
-- ●选的怪兽以外的作为对象的怪兽尽可能特殊召唤。
function c91592030.initial_effect(c)
	-- ①：以自己墓地3只怪兽为对象才能发动。自己从那3只之中选1只。那之后，对方从以下效果选1个，自己让那个效果适用。●选的怪兽特殊召唤。●选的怪兽以外的作为对象的怪兽尽可能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c91592030.target)
	e1:SetOperation(c91592030.activate)
	c:RegisterEffect(e1)
end
-- 定义墓地对象筛选函数filter：检查怪兽是否可以被当前效果正常特殊召唤。
function c91592030.filter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标函数target：检查自己怪兽区有空位且自己墓地至少有3只可作为对象的怪兽，并选择其中3只作为对象。
function c91592030.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性修正建议/YGO304】对象转移校验if chkc中仅判断了chkc:IsLocation(LOCATION_GRAVE)而缺少控制者限定chkc:IsControler(tp)，与卡文“自己墓地”及同函数单侧Duel.IsExistingTarget(tp,LOCATION_GRAVE,0,...)不一致。当前OCG暂无非场上转对象卡故暂不致错，属防御性一致性问题，建议补充chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c91592030.filter(chkc,e,tp) end
	-- 在合法性检查阶段（chk==0），确认自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地至少存在3只满足filter且可作为对象的怪兽。
		and Duel.IsExistingTarget(c91592030.filter,tp,LOCATION_GRAVE,0,3,nil,e,tp) end
	-- 向玩家发送选择提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择3只满足filter的怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,c91592030.filter,tp,LOCATION_GRAVE,0,3,3,nil,e,tp)
end
-- 效果处理activate：获取仍关联连锁的对象怪兽（若不足3只则直接结束），自己从中选1只并移出原组；再由对方在两个选项中择一，若选0则特召选中的1只，若选1则在考虑空位与青眼精灵龙限制后尽量特召其余对象。
function c91592030.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与本效果相关联的所有对象卡组g。
	local g=Duel.GetTargetsRelateToChain()
	if #g~=3 then return end
	-- 若自己可用怪兽区数量小于0则返回（注：GetLocationCount正常返回非负整数，该判断实际上不会触发；若空位为0则后续特殊召唤分支自然不执行）。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<0 then return end
	-- 向发动玩家发送选择提示：“请选择要操作的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	local sg=g:Select(tp,1,1,nil)
	-- 对发动玩家所选出的1只怪兽播放指示选择的动画提示（HintSelection）。
	Duel.HintSelection(sg)
	g:RemoveCard(sg:GetFirst())
	-- 让对方玩家（1-tp）在“选的怪兽特殊召唤”与“选的怪兽以外的作为对象的怪兽尽可能特殊召唤”之间选择1个效果。
	local opt=Duel.SelectOption(1-tp,aux.Stringid(91592030,0),aux.Stringid(91592030,1))  --"选的怪兽特殊召唤/选的怪兽以外的作为对象的怪兽尽可能特殊召唤"
	if opt==0 then
		-- 若对方选择第1个选项，则将自己选中的那1只怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	else
		-- 获取自己场上当前可用的怪兽区空位数ft。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		if ft>0 then
			local sg2=g
			if ft<#g then
				-- 向玩家发送选择提示：“请选择要特殊召唤的卡”。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				sg2=g:Select(tp,ft,ft,nil)
			end
			-- 将最终选定的怪兽组sg2表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg2,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
