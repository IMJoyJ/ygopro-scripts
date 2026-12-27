--エクシーズ・リモーラ
-- 效果：
-- ①：这张卡可以把自己场上2个超量素材取除，从手卡特殊召唤。
-- ②：这张卡的①的方法特殊召唤成功时，以自己墓地2只鱼族·4星怪兽为对象才能发动。那些鱼族怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽不能攻击，效果无效化，也不能作表示形式的变更。把这个效果特殊召唤的怪兽作为超量召唤的素材的场合，不是水属性怪兽的超量召唤不能使用。
function c43138260.initial_effect(c)
	-- ①：这张卡可以把自己场上2个超量素材取除，从手卡特殊召唤。（通过EFFECT_SPSUMMON_PROC注册，不入连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c43138260.spcon)
	e1:SetOperation(c43138260.spop)
	e1:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的方法特殊召唤成功时，以自己墓地2只鱼族·4星怪兽为对象才能发动。那些鱼族怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽不能攻击，效果无效化，也不能作表示形式的变更。把这个效果特殊召唤的怪兽作为超量召唤的素材的场合，不是水属性怪兽的超量召唤不能使用。【脚本缺陷/YGO391】结算函数spop2仅检查Card.IsRelateToEffect而未复检种族RACE_FISH（详见第51行）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43138260,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c43138260.spcon2)
	e2:SetTarget(c43138260.sptg2)
	e2:SetOperation(c43138260.spop2)
	c:RegisterEffect(e2)
end
-- ①特召手续的条件函数spcon：检查自己怪兽区有空位且自己场上至少能取除2个超量素材。
function c43138260.spcon(e,c)
	if c==nil then return true end
	-- 检查卡片控制者自己的怪兽区是否至少有1个可用空位。
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己场上能否以特殊召唤原因（REASON_SPSUMMON）取除至少2个超量素材。
		and Duel.CheckRemoveOverlayCard(c:GetControler(),1,0,2,REASON_SPSUMMON)
end
-- ①特召手续的操作函数spop：从自己场上取除2个超量素材完成特殊召唤代价。
function c43138260.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 以特殊召唤原因（REASON_SPSUMMON）让tp从自己场上取除2个超量素材。
	Duel.RemoveOverlayCard(tp,1,0,2,2,REASON_SPSUMMON)
end
-- ②效果的发动条件函数spcon2：检查这张卡是否是通过自身①效果（SUMMON_VALUE_SELF）特殊召唤成功。
function c43138260.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 定义对象筛选函数spfilter：检查卡片是否为鱼族、4星且能以表侧守备表示特殊召唤。
function c43138260.spfilter(c,e,tp)
	return c:IsRace(RACE_FISH) and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的对象选择函数sptg2：校验转对象合法性，并检查是否未受「青眼精灵龙」限制、怪兽区空位至少2个且墓地有2只满足spfilter的怪兽。
function c43138260.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c43138260.spfilter(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 发动前检查（chk==0）自己怪兽区是否至少有2个可用空位（>1）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 发动前检查（chk==0）自己墓地是否至少存在2只满足spfilter的怪兽作为对象。
		and Duel.IsExistingTarget(c43138260.spfilter,tp,LOCATION_GRAVE,0,2,nil,e,tp) end
	-- 向tp发送选择提示消息HINTMSG_SPSUMMON（请选择要特殊召唤的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从自己墓地选择2只鱼族·4星可特召怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c43138260.spfilter,tp,LOCATION_GRAVE,0,2,2,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），对象为所选2只怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,0)
end
-- ②效果的处理函数spop2：复检对象关联性、空位与「青眼精灵龙」限制后，逐只以表侧守备表示特殊召唤并附加不能攻击、效果无效、不能变更表示形式以及仅能用于水属性超量召唤的限制。
function c43138260.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象卡组并过滤出仍与本效果有联系的卡。【脚本缺陷/YGO391】卡文明文在效果处理句再次限定“那些鱼族怪兽”，但此处仅检查Card.IsRelateToEffect而未复检RACE_FISH；若连锁处理时受到《不死世界》等改变墓地种族的效果影响，非鱼族怪兽仍会被违规特殊召唤，应补充种族过滤条件（c:IsRelateToEffect(e) and c:IsRace(RACE_FISH)）。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()==0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<g:GetCount() or (g:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)) then return end
	local c=e:GetHandler()
	local tc=g:GetFirst()
	while tc do
		-- 分步将对象怪兽tc以表侧守备表示特殊召唤到自己场上（后续配合SpecialSummonComplete统一完成）。
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 这个效果特殊召唤的怪兽不能攻击（注册EFFECT_CANNOT_ATTACK单卡效果）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 效果无效化（注册EFFECT_DISABLE使怪兽效果无效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 效果无效化（注册EFFECT_DISABLE_EFFECT配合RESET_TURN_SET使其持续至变为里侧或离场）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetValue(RESET_TURN_SET)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
		-- 也不能作表示形式的变更（注册EFFECT_CANNOT_CHANGE_POSITION单卡效果）。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e4)
		-- 把这个效果特殊召唤的怪兽作为超量召唤的素材的场合，不是水属性怪兽的超量召唤不能使用（注册EFFECT_CANNOT_BE_XYZ_MATERIAL及限制函数xyzlimit）。
		local e5=Effect.CreateEffect(c)
		e5:SetType(EFFECT_TYPE_SINGLE)
		e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
		e5:SetValue(c43138260.xyzlimit)
		e5:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e5)
		tc=g:GetNext()
	end
	-- 完成全部SpecialSummonStep分步特殊召唤处理并统一触发相关时点。
	Duel.SpecialSummonComplete()
end
-- 超量素材属性限制函数xyzlimit：若要超量召唤的怪兽c不是水属性（ATTRIBUTE_WATER），则返回true禁止作为其超量素材。
function c43138260.xyzlimit(e,c)
	if not c then return false end
	return not c:IsAttribute(ATTRIBUTE_WATER)
end
