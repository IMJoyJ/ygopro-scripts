--カメンレオン
-- 效果：
-- 这张卡在自己场上没有5星以上的怪兽存在的场合才能召唤。这张卡的效果发动的回合，自己不用从额外卡组的特殊召唤以及这张卡的效果不能特殊召唤。
-- ①：这张卡召唤成功时，以自己墓地1只守备力0的怪兽为对象才能发动。那只怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
function c53573406.initial_effect(c)
	-- 这张卡在自己场上没有5星以上的怪兽存在的场合才能召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(c53573406.sumcon)
	c:RegisterEffect(e1)
	-- ①：这张卡召唤成功时，以自己墓地1只守备力0的怪兽为对象才能发动。那只怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(53573406,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCost(c53573406.spcost)
	e2:SetTarget(c53573406.sptg)
	e2:SetOperation(c53573406.spop)
	c:RegisterEffect(e2)
	-- 注册自定义特殊召唤活动计数器，用于记录玩家本回合是否进行过不符合counterfilter的特殊召唤
	Duel.AddCustomActivityCounter(53573406,ACTIVITY_SPSUMMON,c53573406.counterfilter)
end
-- 定义计数器允许的特殊召唤范围：仅允许从额外卡组进行的特殊召唤（返回false的其他特殊召唤会增加计数）
function c53573406.counterfilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
-- 判断是否为场上表侧表示且等级5星以上的怪兽
function c53573406.cfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(5)
end
-- 禁止通常召唤条件：当自己怪兽区存在5星以上表侧表示怪兽时，这张卡不能通常召唤
function c53573406.sumcon(e)
	-- 检查自己怪兽区域是否存在至少1只表侧表示的5星以上怪兽
	return Duel.IsExistingMatchingCard(c53573406.cfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 发动誓约代价检查与施加限制：要求本回合此前未进行过非额外卡组特殊召唤，并在本回合结束前禁止再从额外卡组以外特殊召唤（自身效果除外）
function c53573406.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验发动代价：确认本回合自己未进行过从额外卡组以外的特殊召唤
	if chk==0 then return Duel.GetCustomActivityCount(53573406,tp,ACTIVITY_SPSUMMON)==0 end
	local fid=e:GetHandler():GetFieldID()
	e:SetLabel(fid)
	-- 这张卡的效果发动的回合，自己不用从额外卡组的特殊召唤以及这张卡的效果不能特殊召唤。（真缺陷[YGO389]：c53573406.sumlimit第48行直接调用se:GetLabel()且未对se判空，在非连锁特招校验路径se为nil时会触发Lua运行时报错）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabel(fid)
	e1:SetTarget(c53573406.sumlimit)
	-- 将本回合不能从额外卡组以外特殊召唤的誓约效果注册给发动玩家
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制回调：排除自身效果（label匹配）以及从额外卡组的特殊召唤（真缺陷[YGO389]：第48行缺少se判空保护，se为nil时会运行时报错）
function c53573406.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 真缺陷[YGO389]：EFFECT_CANNOT_SPECIAL_SUMMON的SetTarget回调直接解引用第7参数se调用se:GetLabel()，未做判空保护。当引擎执行非效果特招（如规则特招/同调/超量/连接/灵摆等）或IsPlayerCanSpecialSummon*路径校验时se可能为nil，将导致Lua运行时报错（attempt to index a nil value）；应改为return (not se or e:GetLabel()~=se:GetLabel()) and not c:IsLocation(LOCATION_EXTRA)
	return e:GetLabel()~=se:GetLabel() and not c:IsLocation(LOCATION_EXTRA)
end
-- 过滤自己墓地中守备力为0且能够以表侧守备表示特殊召唤的怪兽
function c53573406.filter(c,e,tp)
	return c:IsDefense(0) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动对象与合法性检查：确认怪兽区有空位且自己墓地存在守备力0的可特殊召唤怪兽，并选取1只为对象
function c53573406.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c53573406.filter(chkc,e,tp) end
	-- 检查阶段确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地存在至少1只符合条件的守备力0怪兽可成为对象
		and Duel.IsExistingTarget(c53573406.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 以自己墓地1只守备力0且可表侧守备特招的怪兽为对象
	local g=Duel.SelectTarget(tp,c53573406.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息，登记目标卡片与数量1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：检查怪兽区空位与对象关联性，将目标怪兽表侧守备表示特殊召唤并使其效果无效化
function c53573406.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己主要怪兽区没有空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取本次效果发动时选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与本效果保持联系，则分步将其以表侧守备表示特殊召唤到自己场上
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 这个效果特殊召唤的怪兽的效果无效化。（附加EFFECT_DISABLE无效其场上效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化。（附加EFFECT_DISABLE_EFFECT无效其发动的效果，变为里侧表示时重置）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程并触发相关召唤成功时点
	Duel.SpecialSummonComplete()
end
