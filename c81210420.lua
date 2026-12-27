--マジカルシルクハット
-- 效果：
-- ①：对方战斗阶段才能发动。从卡组选2张魔法·陷阱卡，那2张卡当作通常怪兽卡（攻/守0）使用，和自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。这个效果从卡组特殊召唤的卡不在战斗阶段内不能存在，战斗阶段结束时破坏。
function c81210420.initial_effect(c)
	-- ①：对方战斗阶段才能发动。从卡组选2张魔法·陷阱卡，那2张卡当作通常怪兽卡（攻/守0）使用，和自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_BATTLE_START+TIMING_BATTLE_END)
	e1:SetCondition(c81210420.condition)
	e1:SetTarget(c81210420.target)
	e1:SetOperation(c81210420.activate)
	c:RegisterEffect(e1)
end
-- 检查发动条件：必须是对方回合且当前处于战斗阶段。
function c81210420.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前不是自己的回合，且阶段处于战斗阶段开始至战斗阶段结束之间。
	return Duel.GetTurnPlayer()~=tp and (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- 过滤己方主要怪兽区的可选怪兽：必须位于主要怪兽区（序列号小于5），且当前已为里侧守备表示或可以变成里侧守备表示。
function c81210420.filter(c)
	return c:GetSequence()<5 and (c:IsPosition(POS_FACEDOWN_DEFENSE) or c:IsCanTurnSet())
end
-- 过滤卡组中可选的魔法·陷阱卡：必须是魔法或陷阱卡，且玩家可以将该卡当作无种族无属性0/0通常怪兽里侧守备表示特殊召唤。
function c81210420.spfilter(c,e,tp)
	-- 检查卡片是否为魔法·陷阱卡，且是否满足作为通常怪兽卡里侧守备表示特殊召唤的全局判定。
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and Duel.IsPlayerCanSpecialSummonMonster(tp,c:GetCode(),nil,TYPE_MONSTER+TYPE_NORMAL,0,0,0,0,0,POS_FACEDOWN_DEFENSE)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true,POS_FACEDOWN_DEFENSE)
end
-- 检查发动合法性并登记操作信息：需己方有可盖放的主要怪兽区怪兽、未受青眼精灵龙等限制同时特招2只以上、至少有2个怪兽格且卡组有2张可特招的魔陷。
function c81210420.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否存在至少1只满足条件的怪兽可参与混合洗切。
	if chk==0 then return Duel.IsExistingMatchingCard(c81210420.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区域是否至少有2个可用空位用于放置从卡组特殊召唤的2张魔法·陷阱卡。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己卡组是否存在至少2张满足 spfilter 条件的魔法·陷阱卡。
		and Duel.IsExistingMatchingCard(c81210420.spfilter,tp,LOCATION_DECK,0,2,nil,e,tp)
	end
	-- 【真实脚本缺陷·YGO266关联】登记特殊召唤2只怪兽的操作信息，但最后一个参数 target_param 写成了 0 而非 LOCATION_DECK！由于未标注 LOCATION_DECK，依赖操作信息判定「从卡组特殊召唤」的《灰流丽》等效果将无法连锁魔术礼帽（官方裁定明确视为从卡组特殊召唤），应将 0 改为 LOCATION_DECK。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,0)
end
-- 效果处理：再次校验青眼精灵龙限制、空位与卡组魔陷数量后，选1只自己怪兽与2张卡组魔陷，将怪兽变为里侧守备，把2张魔陷改成通常怪兽状态后里侧守备特殊召唤并混合洗切，最后注册战斗阶段结束时破坏的延迟效果。
function c81210420.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 处理时若自己怪兽区域可用空位不足2个，则不继续处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 获取自己卡组中所有满足特殊召唤条件的魔法·陷阱卡集合。
	local g=Duel.GetMatchingGroup(c81210420.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	if g:GetCount()<2 then return end
	-- 向玩家显示选择提示：请选择效果的对象（实际为不取对象，处理时才选择怪兽）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己主要怪兽区选择1只满足条件的怪兽。
	local g2=Duel.SelectMatchingCard(tp,c81210420.filter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g2:GetFirst()
	if not tc or tc:IsImmuneToEffect(e) then return end
	-- 向玩家显示选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=g:Select(tp,2,2,nil)
	if tc:IsFaceup() then
		-- 若选中的自己怪兽为表侧表示，则将其变为里侧守备表示。
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
		tc:ClearEffectRelation()
	end
	local tg=sg:GetFirst()
	local fid=e:GetHandler():GetFieldID()
	while tg do
		-- 那2张卡当作通常怪兽卡（攻/守0）使用，和自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。
		local e1=Effect.CreateEffect(tg)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(TYPE_NORMAL+TYPE_MONSTER)
		e1:SetReset(RESET_EVENT+0x47c0000)
		tg:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_REMOVE_RACE)
		e2:SetValue(RACE_ALL)
		tg:RegisterEffect(e2,true)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_REMOVE_ATTRIBUTE)
		e3:SetValue(0xff)
		tg:RegisterEffect(e3,true)
		local e4=e1:Clone()
		e4:SetCode(EFFECT_SET_BASE_ATTACK)
		e4:SetValue(0)
		tg:RegisterEffect(e4,true)
		local e5=e1:Clone()
		e5:SetCode(EFFECT_SET_BASE_DEFENSE)
		e5:SetValue(0)
		tg:RegisterEffect(e5,true)
		tg:RegisterFlagEffect(81210420,RESET_EVENT+0x47c0000+RESET_PHASE+PHASE_BATTLE,0,1,fid)
		tg:SetStatus(STATUS_NO_LEVEL,true)
		tg=sg:GetNext()
	end
	-- 【真实脚本缺陷·YGO266】此处确实是从卡组将2张魔法·陷阱卡当作通常怪兽里侧守备表示特殊召唤（官方 FAQ 已明确视为从卡组特殊召唤）；因第32行 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,0) 漏标 LOCATION_DECK（写成了 0），会导致《灰流丽》等连锁「从卡组特殊召唤」的效果无法发动；注：引擎提示中附带提到的 CATEGORY_DECKDES 不适用于特招，正确修复是在第32行将 target_param 改为 LOCATION_DECK。
	Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEDOWN_DEFENSE)
	-- 向对方确认从卡组特殊召唤的这2张魔法·陷阱卡。
	Duel.ConfirmCards(1-tp,sg)
	sg:AddCard(tc)
	-- 将这2张里侧特殊召唤的卡与选中的1只里侧守备表示怪兽一起混合洗切并重新摆放。
	Duel.ShuffleSetCard(sg)
	sg:RemoveCard(tc)
	sg:KeepAlive()
	-- 这个效果从卡组特殊召唤的卡不在战斗阶段内不能存在，战斗阶段结束时破坏。
	local de=Effect.CreateEffect(e:GetHandler())
	de:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	de:SetCode(EVENT_PHASE+PHASE_BATTLE)
	de:SetReset(RESET_PHASE+PHASE_BATTLE)
	de:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	de:SetCountLimit(1)
	de:SetLabel(fid)
	de:SetLabelObject(sg)
	de:SetOperation(c81210420.desop)
	-- 注册在战斗阶段结束时触发的延迟破坏效果de，不入连锁并无视抗性标记。
	Duel.RegisterEffect(de,tp)
end
-- 过滤仍带有本次效果对应FieldID标记的卡片，用于战斗阶段结束时的破坏与送墓处理。
function c81210420.desfilter(c,fid)
	return c:GetFlagEffectLabel(81210420)==fid
end
-- 战斗阶段结束时的破坏处理：筛选出仍带标记的卡片组，销毁引用组后先执行效果破坏，若仍有残留标记则强制送去墓地。
function c81210420.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local fid=e:GetLabel()
	local tg=g:Filter(c81210420.desfilter,nil,fid)
	g:DeleteGroup()
	-- 将战斗阶段结束时仍留在场上的、由本效果从卡组特殊召唤的卡破坏。
	Duel.Destroy(tg,REASON_EFFECT)
	local tg2=tg:Filter(c81210420.desfilter,nil,fid)
	-- 若被破坏后仍有残留标记的卡（例如因某些效果未能被破坏离场），则以效果将其送去墓地。
	Duel.SendtoGrave(tg2,REASON_EFFECT)
end
