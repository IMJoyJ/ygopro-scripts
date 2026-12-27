--覇王龍の魂
-- 效果：
-- ①：把基本分支付一半才能发动。把1只「霸王龙 扎克」从额外卡组无视召唤条件并效果无效特殊召唤。那只怪兽在下个回合的结束阶段回到持有者的额外卡组。
-- ②：对方把魔法卡的效果发动时，把墓地的这张卡和自己场上1只「霸王龙 扎克」除外才能发动。从自己的手卡·卡组·额外卡组·墓地选「灵摆龙」「超量龙」「同调龙」「融合龙」怪兽各最多1只特殊召唤。
function c92428405.initial_effect(c)
	-- 记录本卡文本记载了「霸王龙 扎克」(13331639)的卡名
	aux.AddCodeList(c,13331639)
	-- ①：把基本分支付一半才能发动。把1只「霸王龙 扎克」从额外卡组无视召唤条件并效果无效特殊召唤。那只怪兽在下个回合的结束阶段回到持有者的额外卡组。［缺陷(YGO334)：activate 中通过 Duel.RegisterEffect 注册的全局效果 e3 错误地设置了 RESET_EVENT+RESETS_STANDARD，这些标志对全局效果无效会被引擎忽略，应仅保留 RESET_PHASE+PHASE_END,2］
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92428405,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c92428405.cost)
	e1:SetTarget(c92428405.target)
	e1:SetOperation(c92428405.activate)
	c:RegisterEffect(e1)
	-- ②：对方把魔法卡的效果发动时，把墓地的这张卡和自己场上1只「霸王龙 扎克」除外才能发动。从自己的手卡·卡组·额外卡组·墓地选「灵摆龙」「超量龙」「同调龙」「融合龙」怪兽各最多1只特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92428405,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c92428405.spcon)
	e2:SetCost(c92428405.spcost)
	e2:SetTarget(c92428405.sptg)
	e2:SetOperation(c92428405.spop)
	c:RegisterEffect(e2)
end
-- ①效果(e1)的发动代价函数：无条件允许发动，支付当前基本分的一半(向下取整)
function c92428405.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 计算当前LP的一半(math.floor)并让发动玩家(tp)支付该数值的LP
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- 「霸王龙 扎克」过滤函数：检查卡号是否为13331639、从额外卡组有可用怪兽区格子，且能无视召唤条件特殊召唤
function c92428405.filter(c,e,tp)
	-- 确认目标卡是「霸王龙 扎克」(13331639)、自己场上存在可从额外卡组特殊召唤该怪兽的空格，且可被本效果无视召唤条件(nocheck=true)特殊召唤
	return c:IsCode(13331639) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果(e1)的发动目标函数：检查额外卡组是否存在可特殊召唤的「霸王龙 扎克」并声明特殊召唤操作信息
function c92428405.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件(chk==0)：自己额外卡组是否存在满足条件的「霸王龙 扎克」
	if chk==0 then return Duel.IsExistingMatchingCard(c92428405.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：声明将从自己额外卡组特殊召唤1只怪兽(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果(e1)的效果处理：从额外卡组选1只「霸王龙 扎克」无视召唤条件特殊召唤，将其效果无效，并注册下个回合结束阶段将其返回额外卡组的全局延迟效果。［缺陷(YGO334)：全局效果 e3 的 SetReset 含无效的 RESET_EVENT+RESETS_STANDARD］
function c92428405.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家(tp)发送提示信息，引导其选择要特殊召唤的怪兽(HINTMSG_SPSUMMON)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家(tp)从额外卡组选择1只满足条件的「霸王龙 扎克」
	local g=Duel.SelectMatchingCard(tp,c92428405.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 以无视召唤条件(nocheck=true)、表侧表示的方式分解特殊召唤所选的「霸王龙 扎克」(SpecialSummonStep)
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
		tc:RegisterFlagEffect(92428405,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
		-- 将特殊召唤出的「霸王龙 扎克」作为怪兽自身的效果无效化(EFFECT_DISABLE)，直到其离场或变为里侧
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 将特殊召唤出的「霸王龙 扎克」已发动或生效中的效果无效化(EFFECT_DISABLE_EFFECT)，直到其离场或变为里侧
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 那只怪兽在下个回合的结束阶段回到持有者的额外卡组。（注册全局延时连续效果 e3 在下个回合结束阶段执行 tdop。［缺陷(YGO334)：e3 通过 Duel.RegisterEffect 注册为全局效果，其 SetReset 包含无效的 RESET_EVENT+RESETS_STANDARD，引擎会忽略它们，仅靠 RESET_PHASE+PHASE_END,2 重置；虽 tdcon 会校验 tc 的 FlagEffect 避免误触发，但 e3 本身仍会残留至第2个结束阶段，应仅保留 RESET_PHASE+PHASE_END,2］）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e3:SetCountLimit(1)
		-- 将当前的回合数记录到 e3 的 Label 中，用于后续在 tdcon 中判断是否为“下个回合”
		e3:SetLabel(Duel.GetTurnCount())
		e3:SetLabelObject(tc)
		e3:SetCondition(c92428405.tdcon)
		e3:SetOperation(c92428405.tdop)
		-- 设置全局效果 e3 的重置条件。［缺陷(YGO334)：e3 是通过 Duel.RegisterEffect 注册的全局效果，全局效果仅响应 RESET_PHASE / RESET_CHAIN，这里的 RESET_EVENT+RESETS_STANDARD 会被 ocgcore 引擎忽略而无效，不会在「霸王龙 扎克」离场时提前清理 e3（仅依靠 RESET_PHASE+PHASE_END,2 在第2个结束阶段重置）；应删去 RESET_EVENT+RESETS_STANDARD+，改为 e3:SetReset(RESET_PHASE+PHASE_END,2)］
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		-- 将延迟回额外的全局效果 e3 注册给玩家 tp
		Duel.RegisterEffect(e3,tp)
	end
	-- 完成分解特殊召唤流程(SpecialSummonComplete)，触发召唤相关事件
	Duel.SpecialSummonComplete()
end
-- e3的触发条件函数：判断当前回合数不等于记录回合数(即已进入下个回合)，且目标「霸王龙 扎克」仍持有本卡的标识效果(92428405)
function c92428405.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 确认当前回合数与发动时记录的回合数不同(确保是下个回合)，且目标怪兽仍持有未重置的标识效果
	return Duel.GetTurnCount()~=e:GetLabel() and tc:GetFlagEffect(92428405)~=0
end
-- e3的效果处理函数：提示卡片动画，并将目标「霸王龙 扎克」以效果原因返回持有者的额外卡组
function c92428405.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 手动播放本卡(92428405)发动效果的动画提示(HINT_CARD)
	Duel.Hint(HINT_CARD,0,92428405)
	local tc=e:GetLabelObject()
	-- 将目标怪兽 tc 以效果原因(REASON_EFFECT)洗回持有者的额外卡组(对额外怪兽即返回额外卡组)
	Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
-- ②效果(e2)的发动条件：对方(1-tp)把魔法卡的效果(TYPE_SPELL)发动时
function c92428405.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and re:IsActiveType(TYPE_SPELL)
end
-- ②效果(e2)的代价怪兽过滤函数：检查自己场上表侧表示的「霸王龙 扎克」能否作为代价除外，且除外后仍能满足后续特殊召唤空位与候选要求
function c92428405.costfilter(c,e,tp)
	return c:IsFaceup() and c:IsCode(13331639) and c:IsAbleToRemoveAsCost()
		-- 检查假设该「霸王龙 扎克」离场后，手卡·卡组·额外卡组·墓地中是否仍存在至少1只可特殊召唤的「灵摆龙」「超量龙」「同调龙」「融合龙」怪兽
		and Duel.IsExistingMatchingCard(c92428405.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp,c)
end
-- ②效果(e2)的特殊召唤候选过滤函数：筛选属于四大龙字段之一且可正常特殊召唤的怪兽，并区分额外卡组与非额外卡组的格子校验
function c92428405.spfilter(c,e,tp,tc)
	if not (c:IsSetCard(0x10f2,0x2073,0x2017,0x1046) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
	if c:IsLocation(LOCATION_EXTRA) then
		-- 若候选怪兽在额外卡组，检查假设代价怪兽 tc 离场后，从额外卡组特殊召唤该怪兽的可用格子数是否大于0
		return Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
	else
		-- 若候选怪兽不在额外卡组，检查假设代价怪兽 tc 离场后，主要怪兽区可用格子数是否大于0
		return Duel.GetMZoneCount(tp,tc)>0
	end
end
-- ②效果(e2)的发动代价函数：打上Label=100标记，检查墓地本卡与场上「霸王龙 扎克」均可作为代价除外后，将两者一起除外
function c92428405.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	local c=e:GetHandler()
	-- 检查发动条件(chk==0)：墓地的本卡可作为代价除外，且自己怪兽区存在满足条件的「霸王龙 扎克」
	if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(c92428405.costfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向发动玩家(tp)发送提示信息，引导其选择要除外的卡(HINTMSG_REMOVE)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家(tp)从自己怪兽区选择1只满足条件的「霸王龙 扎克」作为除外代价
	local g=Duel.SelectMatchingCard(tp,c92428405.costfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	g:AddCard(c)
	-- 将选中的「霸王龙 扎克」与墓地的本卡以表侧表示、代价原因(REASON_COST)一起除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果(e2)的目标函数：配合cost的Label=100跳过重复存在性检查，并声明从手卡·卡组·额外卡组·墓地特殊召唤的操作信息
function c92428405.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()==100 then
			e:SetLabel(0)
			return true
		end
		-- 非cost预检路径下，检查手卡·卡组·额外卡组·墓地是否存在可特殊召唤的四大龙字段怪兽
		return Duel.IsExistingMatchingCard(c92428405.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	e:SetLabel(0)
	-- 设置当前连锁的操作信息：声明将从自己手卡·卡组·额外卡组·墓地特殊召唤至少1只怪兽(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE)
end
-- 额外卡组非灵摆/连接怪兽过滤：筛选额外卡组里侧表示的融合·同调·超量怪兽(占用ft2格子)
function c92428405.exfilter2(c)
	return c:IsLocation(LOCATION_EXTRA) and c:IsFacedown() and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
end
-- 额外卡组表侧灵摆/连接怪兽过滤：筛选额外卡组的连接怪兽或表侧表示的灵摆怪兽(占用ft3格子)
function c92428405.exfilter3(c)
	return c:IsLocation(LOCATION_EXTRA) and (c:IsType(TYPE_LINK) or (c:IsFaceup() and c:IsType(TYPE_PENDULUM)))
end
-- 子组选择校验函数(gcheck)：限制总数量不超过可用格子数ft、各区域数量分别不超过ft1/ft2/ft3/ect，且「灵摆龙」「超量龙」「同调龙」「融合龙」各最多1只
function c92428405.gcheck(g,ft1,ft2,ft3,ect,ft)
	return #g<=ft
		and g:FilterCount(Card.IsLocation,nil,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)<=ft1
		and g:FilterCount(c92428405.exfilter2,nil)<=ft2
		and g:FilterCount(c92428405.exfilter3,nil)<=ft3
		and g:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=ect
		and g:FilterCount(Card.IsSetCard,nil,0x10f2)<=1
		and g:FilterCount(Card.IsSetCard,nil,0x2073)<=1
		and g:FilterCount(Card.IsSetCard,nil,0x2017)<=1
		and g:FilterCount(Card.IsSetCard,nil,0x1046)<=1
end
-- ②效果(e2)的效果处理：计算主要怪兽区与各类型额外区格子数，兼顾「青眼精灵龙」与「召唤之门」限制，按子组校验选1至4只并同时特殊召唤
function c92428405.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己(tp)当前主要怪兽区的可用空格数(ft1)
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取自己(tp)当前可用于特殊召唤里侧融合·同调·超量怪兽的额外格子数(ft2)
	local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
	-- 获取自己(tp)当前可用于特殊召唤表侧灵摆或连接怪兽的额外格子数(ft3)
	local ft3=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM+TYPE_LINK)
	-- 获取自己(tp)当前总计可用的怪兽区格子数(ft)
	local ft=Duel.GetUsableMZoneCount(tp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then
		if ft1>0 then ft1=1 end
		if ft2>0 then ft2=1 end
		if ft3>0 then ft3=1 end
		ft=1
	end
	-- 若受到「召唤之门」(29724053)影响，则将本回合可从额外卡组特殊召唤的剩余上限记入 ect，否则取总格子数 ft
	local ect=(c29724053 and Duel.IsPlayerAffectedByEffect(tp,29724053) and c29724053[tp]) or ft
	local loc=0
	if ft1>0 then loc=loc+LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE end
	if ect>0 and (ft2>0 or ft3>0) then loc=loc+LOCATION_EXTRA end
	if loc==0 then return end
	-- 收集可用区域内受王家长眠之谷保护过滤(aux.NecroValleyFilter)后可特殊召唤的所有候选怪兽组
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c92428405.spfilter),tp,loc,0,nil,e,tp)
	if sg:GetCount()==0 then return end
	-- 向发动玩家(tp)发送提示信息，引导其选择要特殊召唤的怪兽(HINTMSG_SPSUMMON)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local rg=sg:SelectSubGroup(tp,c92428405.gcheck,false,1,4,ft1,ft2,ft3,ect,ft)
	-- 将选中的怪兽组(rg)以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(rg,0,tp,tp,false,false,POS_FACEUP)
end
