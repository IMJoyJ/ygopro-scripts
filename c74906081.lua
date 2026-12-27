--睨み統べるスネークアイズ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上的「蛇眼」怪兽的等级合计是2星以上的场合，可以从以下效果选择1个发动。
-- ●以对方的场上（表侧表示）·墓地1只怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
-- ●以自己·对方场上1张当作永续魔法卡使用的怪兽卡为对象才能发动。那张卡在自己场上特殊召唤。
local s,id,o=GetID()
-- 卡片初始化：注册速攻魔法卡的发动效果e1，设置每回合只能发动1张的誓约限制、提示时点、取对象属性以及条件/目标/处理函数。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上的「蛇眼」怪兽的等级合计是2星以上的场合，可以从以下效果选择1个发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end
-- 条件过滤函数：检查怪兽是否表侧表示、属于「蛇眼」字段且拥有1以上的等级。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x19c) and c:IsLevelAbove(1)
end
-- 发动条件：检查自己场上表侧表示的「蛇眼」怪兽的等级合计是否大于1（即2星以上）。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 汇总自己怪兽区所有符合条件的「蛇眼」怪兽的等级总和，并判断是否达到2以上。
	return Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil):GetSum(Card.GetLevel)>1
end
-- 第1个分支目标过滤函数：检查是否为表侧表示或墓地的怪兽，且其原本持有者对应的魔陷区仍有足够空位（若原本持有者是自己则需扣除手牌发动占用的格子）。
function s.mfilter(c,tp,ft)
	if not (c:IsFaceupEx() and c:IsType(TYPE_MONSTER)) then return false end
	local p=c:GetOwner()
	if p~=tp then ft=0 end
	local r=LOCATION_REASON_TOFIELD
	if not c:IsControler(p) then r=LOCATION_REASON_CONTROL end
	-- 判断目标怪兽原本持有者的魔法与陷阱区域可用空位数是否大于所需的预留格数ft。
	return Duel.GetLocationCount(p,LOCATION_SZONE,tp,r)>ft
end
-- 第2个分支目标过滤函数：检查是否为原本类型含怪兽、当前当作永续魔法卡使用的卡，且可被本效果特殊召唤。
function s.sfilter(c,e,tp)
	return c:GetOriginalType()&TYPE_MONSTER>0 and c:GetType()&TYPE_CONTINUOUS+TYPE_SPELL==TYPE_CONTINUOUS+TYPE_SPELL
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- Target函数前半段：针对已被选作对象后的chkc二次校验（按e:GetLabel()区分第1分支的对方场上/墓地怪兽或第2分支的双方场上魔陷区怪兽卡）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==1 then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_MZONE) and chkc:IsControler(1-tp)
			and s.mfilter(chkc,tp,0)
		else return chkc:IsOnField() and s.sfilter(chkc,e,tp) end
	end
	local ft=e:IsHasType(EFFECT_TYPE_ACTIVATE) and e:GetHandler():IsLocation(LOCATION_HAND) and 1 or 0
	-- 判断第1分支是否可行：对方怪兽区或墓地是否存在至少1只满足s.mfilter的可选对象怪兽。
	local b1=Duel.IsExistingTarget(s.mfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil,tp,ft)
	-- 判断自己主要怪兽区是否存在可用空位以供特殊召唤。
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查双方场上是否存在至少1张满足s.sfilter的可特殊召唤永续魔法化怪兽卡。【轻微脚本缺陷】此处使用Duel.IsExistingMatchingCard而非Duel.IsExistingTarget，未检查卡片能否成为效果对象，可能导致部分不能成为对象的卡使b2误判为true。
		and Duel.IsExistingMatchingCard(s.sfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	local op=aux.SelectFromOptions(tp,{b1,aux.Stringid(id,1)},{b2,aux.Stringid(id,2)})  --"放置怪兽/特殊召唤"
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(0)
		-- 提示玩家选择要放置到魔陷区的效果对象怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		-- 优先从对方怪兽区选择（不足则从墓地选择）1只满足条件的怪兽作为对象。
		local g=aux.SelectTargetFromFieldFirst(tp,s.mfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil,tp,0)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从双方场上选择1张当作永续魔法卡使用的怪兽卡作为对象。
		local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,e,tp)
		-- 声明本效果处理涉及将所选1张卡特殊召唤的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	end
end
-- 效果处理总入口：根据发动时选择的选项标签op，分别调用放置分支s.mvop或特召分支s.spop。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		s.mvop(e,tp,eg,ep,ev,re,r,rp)
	elseif op==2 then
		s.spop(e,tp,eg,ep,ev,re,r,rp)
	end
end
-- 放置分支处理函数：若对象仍与效果保持联系且不受免疫，则将其移至原本持有者的魔陷区表侧表示放置，并赋予其变为永续魔法卡的效果。【脚本缺陷】缺少not tc:IsForbidden()校验，见ID 21。
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e)
		-- 【真实脚本缺陷/YGO382】将目标怪兽表侧表示移入其原本持有者的魔法与陷阱区域。本分支可选择对方墓地（场外）怪兽，但ocgcore的Duel.MoveToField与PROCESSOR_MOVETOFIELD均不校验STATUS_FORBIDDEN，且脚本的s.mfilter和s.mvop都缺少not c:IsForbidden() / IsCanBePlacedOnField()校验。若目标处于《禁止令》等禁止状态，会违背官方裁定（fid=10758）仍将其置入魔陷区。正确思路：在s.mfilter与s.mvop中补充not c:IsForbidden()判定。
		and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置（赋予不可无效的EFFECT_CHANGE_TYPE将其类型改为TYPE_SPELL+TYPE_CONTINUOUS）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
-- 特召分支处理函数：若对象卡仍与本效果保持联系，则将其表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与本效果保持联系，则将其以表侧表示特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
