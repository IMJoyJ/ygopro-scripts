--H・C アンブッシュ・ソルジャー
-- 效果：
-- 自己的准备阶段时，把场上的这张卡解放才能发动。可以从自己的手卡·墓地选「英豪挑战者 伏击兵」以外的最多2只名字带有「英豪挑战者」的怪兽特殊召唤。「英豪挑战者 伏击兵」的这个效果1回合只能使用1次。这个效果特殊召唤成功时，可以通过把墓地的这张卡从游戏中除外，自己场上的全部名字带有「英豪挑战者」的怪兽的等级变成1星。
function c92609670.initial_effect(c)
	-- 自己的准备阶段时，把场上的这张卡解放才能发动。可以从自己的手卡·墓地选「英豪挑战者 伏击兵」以外的最多2只名字带有「英豪挑战者」的怪兽特殊召唤。「英豪挑战者 伏击兵」的这个效果1回合只能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92609670,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,92609670)
	e1:SetCondition(c92609670.spcon)
	e1:SetCost(c92609670.spcost)
	e1:SetTarget(c92609670.sptg)
	e1:SetOperation(c92609670.spop)
	c:RegisterEffect(e1)
	-- 这个效果特殊召唤成功时，可以通过把墓地的这张卡从游戏中除外，自己场上的全部名字带有「英豪挑战者」的怪兽的等级变成1星。（注：lvcost中错误使用了IsAbleToRemove而非IsAbleToRemoveAsCost）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92609670,1))  --"等级变化"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CUSTOM+92609670)
	e2:SetCost(c92609670.lvcost)
	e2:SetTarget(c92609670.lvtg)
	e2:SetOperation(c92609670.lvop)
	c:RegisterEffect(e2)
end
-- 定义e1的发动条件函数：当前为自己的回合（配合准备阶段时点）
function c92609670.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- 定义e1的发动代价函数：检查并解放场上的这张卡作为代价
function c92609670.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将场上的这张卡以REASON_COST原因解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义特召过滤器：排除「英豪挑战者 伏击兵」（92609670），为「英豪挑战者」系列（0x106f）且可特殊召唤的怪兽
function c92609670.filter(c,e,tp)
	return not c:IsCode(92609670) and c:IsSetCard(0x106f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义e1的发动目标函数：考虑到自身解放后腾出的格子，检查自己场上空间及手卡·墓地是否有可特召怪兽
function c92609670.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查解放自身前怪兽区域空格数大于-1（即解放自身后至少有1个空位）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己手卡·墓地是否存在符合条件的「英豪挑战者」怪兽
		and Duel.IsExistingMatchingCard(c92609670.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁包含从自己手卡·墓地特殊召唤1只以上怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 定义e1的效果处理函数：从手卡·墓地最多特召2只符合条件的怪兽（受青眼精灵龙限制时最多1只），成功后触发单体自定义时点以询问发动e2
function c92609670.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 计算本次最多可特殊召唤的数量（取当前怪兽区空格数与2的较小值）
	local ft=math.min((Duel.GetLocationCount(tp,LOCATION_MZONE)),2)
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·墓地（受王家长眠之谷限制）选择1至ft只符合条件的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c92609670.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,ft,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		-- 特殊召唤成功后为这张卡触发自定义单体事件EVENT_CUSTOM+92609670，用于后续连锁发动墓地变星效果e2
		Duel.RaiseSingleEvent(e:GetHandler(),EVENT_CUSTOM+92609670,e,0,tp,tp,0)
	end
end
-- 定义e2的发动代价函数：检查并除外墓地中的这张卡作为代价（注：chk==0分支谓词有误）
function c92609670.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- [缺陷 YGO352] 代价校验使用了非代价谓词IsAbleToRemove()，但下一行以REASON_COST执行Duel.Remove；在禁止作为代价除外等规则环境下判定结果与IsAbleToRemoveAsCost()不同，可能导致非法发动或漏判，应改用e:GetHandler():IsAbleToRemoveAsCost()。
	if chk==0 then return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsAbleToRemove() end
	-- 将墓地的这张卡以REASON_COST原因表侧除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- 定义等级变更过滤器：自己场上表侧表示、属于「英豪挑战者」系列且等级在2星以上的怪兽
function c92609670.lvfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x106f) and c:IsLevelAbove(2)
end
-- 定义e2的发动目标函数：检查自己场上是否存在符合等级变更条件的怪兽
function c92609670.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否存在表侧表示且等级2星以上的「英豪挑战者」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c92609670.lvfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- 定义e2的效果处理函数：获取自己场上符合条件的「英豪挑战者」怪兽，循环赋予单卡效果将其等级变为1星
function c92609670.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域所有满足lvfilter条件的怪兽组
	local g=Duel.GetMatchingGroup(c92609670.lvfilter,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	while tc do
		-- 自己场上的全部名字带有「英豪挑战者」的怪兽的等级变成1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
