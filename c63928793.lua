--白鴉の森の女主人ディアベルゼ
local s,id,o=GetID()
-- 初始化卡片效果：设置融合召唤手续，注册①的特殊召唤成功时将己方怪兽置入魔陷区并弹卡的效果、②的依双方场上魔陷数量提升攻守的效果，以及③的融合召唤后不能作为融合素材的限制。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：以融合或同调怪兽1只＋魔法师族或幻想魔族怪兽1只作为融合素材。
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionType,TYPE_FUSION+TYPE_SYNCHRO),aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER+RACE_ILLUSION),true)
	-- ①：这张卡特殊召唤的场合才能发动。把自己怪兽区域的怪兽任意数量当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。那之后，可以选最多有自己场上的魔法·陷阱卡数量的场上的卡回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.mvtg)
	e1:SetOperation(s.mvop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力上升双方场上的魔法·陷阱卡数量×700（并通过e3克隆同样提升守备力）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- ③：融合召唤的这张卡在怪兽区域表侧表示存在的场合，不能作为融合素材。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e4:SetValue(1)
	e4:SetCondition(s.nfcon)
	c:RegisterEffect(e4)
end
s.material_type=TYPE_SYNCHRO+TYPE_FUSION
-- 过滤可放入魔陷区的己方怪兽，检查其原本持有者的魔陷区是否有空位（控制权转移时使用控制变更原因检查）。
function s.mvfilter(c,tp)
	local r=LOCATION_REASON_TOFIELD
	if not c:IsControler(c:GetOwner()) then r=LOCATION_REASON_CONTROL end
	-- 确认该卡处于怪兽区且其原本持有者的魔法与陷阱区域有剩余空格。
	return c:IsLocation(LOCATION_MZONE) and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE,tp,r)>0
end
-- ①效果发动检查：确认己方怪兽区存在至少1只可放入其原本持有者魔陷区的怪兽。
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区是否存在可移动至魔陷区的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.mvfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
end
-- 辅助判断函数：检测卡片c的原本持有者是否为玩家tp。
function s.IsOwner(c,tp)
	return c:GetOwner()==tp
end
-- 子集校验函数：确保选中的己方原本持有卡数量与对方原本持有卡数量分别不超过各自魔陷区空位数。
function s.gcheck(g,tp,ft1,ft2)
	return g:FilterCount(s.IsOwner,nil,tp)<=ft1
		and g:FilterCount(s.IsOwner,nil,1-tp)<=ft2
end
-- ①效果处理：选择任意数量己方怪兽区怪兽当作永续魔法置于原持有者魔陷区，随后可按己方场上魔陷数量把场上至多该数量的卡返回手卡。
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方魔法与陷阱区域的可用空位数。
	local ft1=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 获取对方魔法与陷阱区域因控制权变更可放置的可用空位数。
	local ft2=Duel.GetLocationCount(1-tp,LOCATION_SZONE,tp,LOCATION_REASON_CONTROL)
	-- 获取己方怪兽区中所有可被移动至魔陷区的怪兽组。
	local g=Duel.GetMatchingGroup(s.mvfilter,tp,LOCATION_MZONE,0,nil,tp)
	if g:GetCount()>0 then
		-- 提示玩家选择要放置到魔法与陷阱区域的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		local sg=g:SelectSubGroup(tp,s.gcheck,false,1,g:GetCount(),tp,ft1,ft2)
		-- 为选中的怪兽播放被选择的提示动画。
		Duel.HintSelection(sg)
		-- 遍历选中的每张怪兽，逐一执行向魔陷区的移动操作。
		for tc in aux.Next(sg) do
			if tc:IsType(TYPE_MONSTER) and not tc:IsImmuneToEffect(e)
				-- 若该卡仍是怪兽且不受此效果影响，将其表侧表示移动至原本持有者的魔陷区。
				and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
				-- 将放置到魔法与陷阱区域的怪兽变更为永续魔法卡。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetCode(EFFECT_CHANGE_TYPE)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
				e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
				tc:RegisterEffect(e1)
			end
		end
		if sg:IsExists(Card.IsLocation,1,nil,LOCATION_SZONE) then
			-- 统计己方场上魔法与陷阱卡的总数，作为可弹回手卡的上限。
			local ct=Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_ONFIELD,0,nil,TYPE_SPELL+TYPE_TRAP)
			-- 确认场上存在可回手卡的卡且数量上限大于0时，询问玩家是否执行返回手卡的追加处理。
			if ct>0 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
				-- 提示玩家选择要返回手卡的场上的卡。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
				-- 从双方场上选择1至ct张可返回手卡的卡。
				local hg=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
				if #hg>0 then
					-- 插入时点中断，使返回手卡与放置魔陷区视为不同时处理。
					Duel.BreakEffect()
					-- 为选中的返回手卡目标播放提示动画。
					Duel.HintSelection(hg)
					-- 将选中的卡以效果返回各自持有者手卡。
					Duel.SendtoHand(hg,nil,REASON_EFFECT)
				end
			end
		end
	end
end
-- ②效果计数过滤函数：筛选属于魔法或陷阱卡的卡片。
function s.atkfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ②效果数值计算函数：统计双方场上所有魔法·陷阱卡数量并乘以700作为攻守加成值。
function s.atkval(e,c)
	-- 计算双方场上魔法·陷阱卡的总数并乘以700。
	return Duel.GetMatchingGroupCount(s.atkfilter,c:GetControler(),LOCATION_ONFIELD,LOCATION_ONFIELD,nil)*700
end
-- ③效果适用条件：确认自身是通过融合召唤出场且在怪兽区表侧表示存在。
function s.nfcon(e)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
end
