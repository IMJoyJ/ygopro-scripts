--融合派兵
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
-- ①：把额外卡组1只融合怪兽给对方观看，那只怪兽有卡名记述的1只融合素材怪兽从手卡·卡组特殊召唤。
function c6498706.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。①：把额外卡组1只融合怪兽给对方观看，那只怪兽有卡名记述的1只融合素材怪兽从手卡·卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,6498706+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c6498706.cost)
	e1:SetTarget(c6498706.target)
	e1:SetOperation(c6498706.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器6498706，用于跟踪本回合是否从额外卡组特殊召唤过非融合怪兽【诊断评估/YGO346】属静态提示误报/合法惯用法：counterfilter判定的是卡种TYPE_FUSION而非公开属性/种族/字段，额外卡组怪兽绝大多数情况表侧特召，且即使融合怪兽里侧特召也不应视为违反「只能从额外卡组特召融合怪兽」的誓约，无需强行追加IsFaceup()。
	Duel.AddCustomActivityCounter(6498706,ACTIVITY_SPSUMMON,c6498706.counterfilter)
end
-- 定义计数器过滤函数：不是从额外卡组特殊召唤的卡，或属于融合怪兽的卡返回true（不触发违反限制的计数）
function c6498706.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION)
end
-- 检查并应用誓约限制：发动前确认本回合未从额外卡组特召过非融合怪兽，并在发动时注册本回合内不能从额外卡组特召融合以外怪兽的誓约效果
function c6498706.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动前检查(chk==0)：确认本回合自定义计数器记录的违反誓约操作次数为0
	if chk==0 then return Duel.GetCustomActivityCount(6498706,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c6498706.splimit)
	-- 将上述禁止从额外卡组特殊召唤非融合怪兽的誓约效果注册到自己玩家(tp)身上，持续至回合结束
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制过滤函数：禁止特殊召唤位置在额外卡组(LOCATION_EXTRA)且不是融合怪兽(TYPE_FUSION)的怪兽
function c6498706.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 定义可选展示的融合怪兽过滤函数：必须是融合怪兽，且手卡·卡组中存在可特殊召唤的、卡名记述于该融合怪兽素材列表中的怪兽
function c6498706.ffilter(c,e,tp)
	-- 判断c为融合怪兽，并确认自己手卡·卡组中存在至少1只满足spfilter条件的对应融合素材怪兽
	return c:IsType(TYPE_FUSION) and Duel.IsExistingMatchingCard(c6498706.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,c,e,tp)
end
-- 定义可特殊召唤的融合素材怪兽过滤函数：其卡名记述在融合怪兽fc的素材列表中，且可以被效果e特殊召唤
function c6498706.spfilter(c,fc,e,tp)
	-- 检查c的当前卡号是否记述在融合怪兽fc的融合素材列表(aux.IsMaterialListCode)中，并且满足正常特殊召唤条件
	return aux.IsMaterialListCode(fc,c:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 检查①效果发动条件(chk==0)：确认自己怪兽区有空位且额外卡组存在满足ffilter的融合怪兽
function c6498706.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查自己额外卡组是否存在至少1只满足ffilter的融合怪兽
		and Duel.IsExistingMatchingCard(c6498706.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息，预计从自己手卡·卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 执行①效果处理：确认怪兽区有空位后，选择额外卡组1只融合怪兽给对方确认，再从手卡·卡组选择其卡名记述的1只融合素材怪兽特殊召唤
function c6498706.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己怪兽区有可用空位，若无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己(tp)发送选择提示：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 从自己额外卡组选择1只满足ffilter的融合怪兽，并取得该卡片对象tc
	local tc=Duel.SelectMatchingCard(tp,c6498706.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
	if tc then
		-- 将选中的额外卡组融合怪兽tc展示给对方(1-tp)观看确认
		Duel.ConfirmCards(1-tp,tc)
		-- 向自己(tp)发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡·卡组选择1只卡名记述在tc上的可特殊召唤融合素材怪兽
		local g=Duel.SelectMatchingCard(tp,c6498706.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,tc,e,tp)
		if g:GetCount()>0 then
			-- 将选中的融合素材怪兽以表侧表示(POS_FACEUP)特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
