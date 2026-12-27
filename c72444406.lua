--エニグマスター・パックビット
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤的场合或者被送去墓地的场合，以自己墓地或对方场上（表侧表示）1只怪兽为对象才能发动。选自己1张手卡丢弃，作为对象的怪兽当作永续陷阱卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
-- ②：这张卡是当作永续陷阱卡使用的场合，自己·对方回合可以发动。自己的魔法与陷阱区域1张表侧表示的怪兽卡特殊召唤。
local s,id,o=GetID()
-- 注册卡片的全部初始效果：同调召唤手续、复苏限制、①同调召唤/送墓时把墓地或对方场上怪兽当作永续陷阱放置（e1/e2），以及②当作永续陷阱时二速特召自己魔陷区表侧怪兽卡（e3）
function s.initial_effect(c)
	-- 设置同调召唤素材要求：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤的场合（e1），以自己墓地或对方场上（表侧表示）1只怪兽为对象才能发动。选自己1张手卡丢弃，作为对象的怪兽当作永续陷阱卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"当作永续陷阱放置"
	e1:SetCategory(CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.sumcon)
	e1:SetTarget(s.mvtg)
	e1:SetOperation(s.mvop)
	c:RegisterEffect(e1)
	-- ①：或者被送去墓地的场合（e2），以自己墓地或对方场上（表侧表示）1只怪兽为对象才能发动。选自己1张手卡丢弃，作为对象的怪兽当作永续陷阱卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"当作永续陷阱放置"
	e2:SetCategory(CATEGORY_HANDES_SELF)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.mvtg)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
	-- ②：这张卡是当作永续陷阱卡使用的场合，自己·对方回合可以发动。自己的魔法与陷阱区域1张表侧表示的怪兽卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.spstg)
	e3:SetOperation(s.spsop)
	c:RegisterEffect(e3)
end
-- 效果e1的发动条件：判定自身是以同调召唤方式特殊召唤成功的
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 过滤函数：筛选自己墓地或对方场上表侧表示的怪兽，且原本持有者的魔陷区有空位（【缺陷】缺少not c:IsForbidden()校验，见id=19）
function s.filter(c,tp)
	local r=LOCATION_REASON_TOFIELD
	if not c:IsControler(c:GetOwner()) then r=LOCATION_REASON_CONTROL end
	return (c:IsType(TYPE_MONSTER) or c:IsLocation(LOCATION_MZONE)) and c:IsFaceupEx()
		-- 检查卡片原本持有者的魔法与陷阱区域是否存在至少1个可用空格（依据控制权是否变化决定用LOCATION_REASON_TOFIELD或LOCATION_REASON_CONTROL）
		and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE,tp,r)>0
end
-- 效果①的Target函数：验证转对象合法性（chkc）并检查存在合法目标且手牌不少于1张（【额外真实缺陷】第56/60行漏传tp参数给s.filter，导致s.filter内tp为nil）
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_MZONE) and s.filter(chkc,tp) end
	-- 发动前检查自己墓地或对方怪兽区是否存在满足s.filter的怪兽（【额外真实缺陷】IsExistingTarget漏传tp参数给s.filter，导致s.filter内tp为nil；应传s.filter,tp,LOCATION_GRAVE,LOCATION_MZONE,1,nil,tp）
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,LOCATION_MZONE,1,nil)
		-- 同时检查自己手卡数量大于0（用于处理时丢弃1张手卡）
		and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 end
	-- 设置当前连锁的丢弃自己手卡操作信息（CATEGORY_HANDES_SELF，数量1）
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	-- 向己方发送提示消息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己墓地或对方场上1只满足s.filter的怪兽作为对象（【额外真实缺陷】SelectTarget漏传tp参数给s.filter，应传s.filter,tp,LOCATION_GRAVE,LOCATION_MZONE,1,1,nil,tp）
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,LOCATION_MZONE,1,1,nil)
	if g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 若选中的对象在墓地，则额外设置涉及墓地的操作信息（CATEGORY_LEAVE_GRAVE）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	end
end
-- 效果①的Operation函数：先选自己1张手卡丢弃，再将对象怪兽移至原本持有者的魔陷区并当作永续陷阱卡使用
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 选自己1张手卡以效果+丢弃原因丢弃，若未成功丢弃1张则中止后续处理
	if Duel.DiscardHand(tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)~=1 then return false end
	if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e)
		-- 将对象怪兽表侧表示移至原本持有者的魔法与陷阱区域。【真实脚本缺陷/YGO382】缺少not c:IsForbidden()校验（s.filter与s.mvop均未检查）。ocgcore的Duel.MoveToField不检查STATUS_FORBIDDEN，当对象卡受「禁止令」等效果禁止使用时，该卡仍会被非法置入魔陷区（违背禁止令/念动力防卫者裁定fid=10758）。修复思路：在s.filter中增加and not c:IsForbidden()，或在s.mvop调用MoveToField前检查not tc:IsForbidden()。
		and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 作为对象的怪兽当作永续陷阱卡使用（赋予不可被无效的EFFECT_CHANGE_TYPE效果，将其类型改为永续陷阱，直至离场或变为里侧表示）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
-- 效果②的发动条件：检查这张卡当前是否被当作永续陷阱卡使用
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetType()==TYPE_TRAP+TYPE_CONTINUOUS
end
-- 过滤函数：筛选自己魔法与陷阱区域中原本是怪兽卡、表侧表示且可被特殊召唤的卡
function s.sfilter(c,e,tp)
	return c:IsLocation(LOCATION_SZONE) and c:GetOriginalType()&TYPE_MONSTER>0
		and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的Target函数：检查自己怪兽区有空位且魔陷区存在满足s.sfilter的表侧怪兽卡，并登记特殊召唤操作信息
function s.spstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己主要怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己魔法与陷阱区域至少存在1张满足s.sfilter的怪兽卡
		and Duel.IsExistingMatchingCard(s.sfilter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 获取自己魔法与陷阱区域中所有符合s.sfilter的怪兽卡集合g
	local g=Duel.GetMatchingGroup(s.sfilter,tp,LOCATION_SZONE,0,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息：预计从g中特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果②的Operation函数：让己方选择自己魔陷区1张符合条件的表侧怪兽卡并以表侧表示特殊召唤
function s.spsop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己魔法与陷阱区域选择1张符合s.sfilter的表侧怪兽卡
	local g=Duel.SelectMatchingCard(tp,s.sfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 将选中的怪兽卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
end
