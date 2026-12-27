--ブロック・ゴーレム
-- 效果：
-- ①：自己墓地的怪兽只有地属性的场合，把这张卡解放，以「积木巨人」以外的自己墓地2只4星以下的岩石族怪兽为对象才能发动。那些岩石族怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能把场上发动的效果发动。
function c72580321.initial_effect(c)
	-- ①：自己墓地的怪兽只有地属性的场合，把这张卡解放，以「积木巨人」以外的自己墓地2只4星以下的岩石族怪兽为对象才能发动。那些岩石族怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能把场上发动的效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72580321,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c72580321.spcon)
	e1:SetCost(c72580321.spcost)
	e1:SetTarget(c72580321.sptg)
	e1:SetOperation(c72580321.spop)
	c:RegisterEffect(e1)
end
-- 判断怪兽的属性是否不是地属性，用于排除非地属性怪兽
function c72580321.cfilter(c)
	return c:GetAttribute()~=ATTRIBUTE_EARTH
end
-- ①效果的发动条件：检查自己墓地至少存在1只怪兽，且全部为地属性怪兽（不含非地属性怪兽）
function c72580321.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地中所有的怪兽卡组成卡片组
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_MONSTER)
	return g:GetCount()>0 and not g:IsExists(c72580321.cfilter,1,nil)
end
-- ①效果的发动代价：确认这张卡可以被解放后，将其解放作为Cost
function c72580321.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 作为发动代价将这张卡（Effect.GetHandler()）解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 筛选①效果可作为对象的怪兽：「积木巨人」(72580321)以外的4星以下岩石族怪兽，且能被该效果特殊召唤
function c72580321.filter(c,e,tp)
	return c:IsLevelBelow(4) and not c:IsCode(72580321) and c:IsRace(RACE_ROCK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的对象检查与发动条件判定：确认未受「青眼精灵龙」限制、场上仍有怪兽区空位，且自己墓地存在至少2只满足条件的岩石族怪兽
function c72580321.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c72580321.filter(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区当前是否有空位（>0）。注意：自身解放后会多空出1格，通常情况下解放前>0等价于解放后>=2；但若自身位于额外怪兽区等特殊布局，用GetMZoneCount(tp,e:GetHandler())>1更精确
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少2只可作为对象的4星以下岩石族怪兽
		and Duel.IsExistingTarget(c72580321.filter,tp,LOCATION_GRAVE,0,2,nil,e,tp) end
	-- 向发动玩家tp发送提示消息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择并锁定2只符合条件的岩石族怪兽作为连锁对象
	local g=Duel.SelectTarget(tp,c72580321.filter,tp,LOCATION_GRAVE,0,2,2,nil,e,tp)
	-- 设置当前连锁的操作信息：预计特殊召唤选中的2只对象怪兽g
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,0)
end
-- ①效果的结算处理：过滤对象后检查空位与「青眼精灵龙」限制，若均满足则逐一特殊召唤并施加本回合不能发动场上效果的限制（注意第42行存在未复检种族的真实缺陷）
function c72580321.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷 YGO391】从当前连锁对象中仅过滤了Card.IsRelateToEffect而未复检Card.IsRace(c,RACE_ROCK)。由于卡文明文在效果处理句再次限定“那些岩石族怪兽”，若连锁中适用了《不死世界》等改变墓地种族的效果，目标不再是岩石族时按规则不能特殊召唤，当前脚本会违规将其特殊召唤；应改为同时检查IsRelateToEffect与IsRace(RACE_ROCK)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<g:GetCount() or (g:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)) then return end
	local tc=g:GetFirst()
	while tc do
		-- 将目标怪兽tc以表侧表示分步特殊召唤到自己场上，若特殊召唤成功则进入分支施加后续效果限制
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽在这个回合不能把场上发动的效果发动。（注：通过EFFECT_TYPE_SINGLE注册EFFECT_CANNOT_TRIGGER并带RESET_EVENT+RESETS_STANDARD，离场即重置，符合“场上发动的效果”）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_TRIGGER)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
		end
		tc=g:GetNext()
	end
	-- 完成本批特殊召唤的后续统一处理（与SpecialSummonStep配对使用）
	Duel.SpecialSummonComplete()
end
