--水精鱗－オーケアビス
-- 效果：
-- 自己的主要阶段时，选择自己场上1只名字带有「水精鳞」的怪兽才能发动。等级合计最多到选择的怪兽的等级以下为止，从卡组把4星以下的名字带有「水精鳞」的怪兽任意数量特殊召唤。那之后，选择的怪兽送去墓地。「水精鳞-深渊水仙女」的效果1回合只能使用1次。
function c28577986.initial_effect(c)
	-- 自己的主要阶段时，选择自己场上1只名字带有「水精鳞」的怪兽才能发动。等级合计最多到选择的怪兽的等级以下为止，从卡组把4星以下的名字带有「水精鳞」的怪兽任意数量特殊召唤。那之后，选择的怪兽送去墓地。「水精鳞-深渊水仙女」的效果1回合只能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetDescription(aux.Stringid(28577986,0))  --"特殊召唤"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,28577986)
	e1:SetTarget(c28577986.target)
	e1:SetOperation(c28577986.operation)
	c:RegisterEffect(e1)
end
-- 定义发动对象过滤条件：自己场上表侧表示、有等级(>0)的「水精鳞」(0x74)怪兽，且卡组存在满足spfilter条件的怪兽
function c28577986.cfilter(c,e,tp)
	local lv=c:GetLevel()
	return lv>0 and c:IsFaceup() and c:IsSetCard(0x74)
		-- 检查卡组中是否存在至少1只等级不超过lv（上限4星）且可特殊召唤的「水精鳞」怪兽
		and Duel.IsExistingMatchingCard(c28577986.spfilter,tp,LOCATION_DECK,0,1,nil,lv,e,tp)
end
-- 定义卡组特殊召唤过滤条件：等级不超过min(lv,4)的「水精鳞」(0x74)怪兽，且可特殊召唤
function c28577986.spfilter(c,lv,e,tp)
	if lv>4 then lv=4 end
	return c:IsLevelBelow(lv) and c:IsSetCard(0x74) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 目标函数：确认自己怪兽区有空位且存在可作为对象的「水精鳞」怪兽，然后取对象并设置送去墓地与特殊召唤操作信息
function c28577986.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c28577986.cfilter(chkc,e,tp) end
	-- 检查自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己怪兽区域是否存在至少1只满足cfilter条件且可作为对象的怪兽
		and Duel.IsExistingTarget(c28577986.cfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 提示玩家tp选择效果对象（之后要送去墓地的怪兽）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp在自己怪兽区选择1只满足cfilter条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,c28577986.cfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计将对象怪兽g送去墓地（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 设置操作信息：预计从自己卡组特殊召唤怪兽（至少1只）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义子组选择条件：所选怪兽的等级合计不超过slv
function c28577986.gselect(g,slv)
	return g:GetSum(Card.GetLevel)<=slv
end
-- 处理函数：检查对象与空位及青眼精灵龙限制后，从卡组选择等级合计不超过对象等级的「水精鳞」怪兽特殊召唤，随后将对象怪兽送去墓地
function c28577986.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 获取自己怪兽区域当前的可用空位数ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	local slv=tc:GetLevel()
	-- 获取卡组中所有满足spfilter条件的「水精鳞」怪兽组sg
	local sg=Duel.GetMatchingGroup(c28577986.spfilter,tp,LOCATION_DECK,0,nil,slv,e,tp)
	if sg:GetCount()==0 then return end
	-- 提示玩家tp选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local tg=sg:SelectSubGroup(tp,c28577986.gselect,false,1,ft,slv)
	-- 将选中的怪兽组tg特殊召唤到自己场上（表侧表示）
	Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	-- 中断当前效果，使之后的送去墓地视为与特殊召唤不同时处理
	Duel.BreakEffect()
	-- [确认缺陷/YGO402] 将对象怪兽tc以效果送去墓地；虽然target中第31行已设置了CATEGORY_TOGRAVE的SetOperationInfo，但第6行e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_TOGRAVE，可能导致依赖Effect.IsHasCategory的效果判定或AI识别无法识别该效果包含送去墓地分类，正确写法应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	Duel.SendtoGrave(tc,REASON_EFFECT)
end
