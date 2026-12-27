--エクシーズ・オーバーディレイ
-- 效果：
-- 不能对应这张卡的发动让魔法·陷阱·怪兽的效果发动。
-- ①：以持有超量素材的对方场上1只超量怪兽为对象才能发动。那只怪兽的超量素材全部取除，作为对象的怪兽回到额外卡组。取除的超量素材之中有怪兽卡的场合，再把那些怪兽从墓地尽可能往对方场上守备表示特殊召唤。这个效果特殊召唤的怪兽的等级下降1星。
function c78610936.initial_effect(c)
	-- 不能对应这张卡的发动让魔法·陷阱·怪兽的效果发动。①：以持有超量素材的对方场上1只超量怪兽为对象才能发动。那只怪兽的超量素材全部取除，作为对象的怪兽回到额外卡组。取除的超量素材之中有怪兽卡的场合，再把那些怪兽从墓地尽可能往对方场上守备表示特殊召唤。这个效果特殊召唤的怪兽的等级下降1星。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c78610936.target)
	e1:SetOperation(c78610936.activate)
	c:RegisterEffect(e1)
end
-- 取对象筛选函数：对方场上表侧表示、持有至少1个超量素材、且能够返回额外卡组的超量怪兽。
function c78610936.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsAbleToExtra() and c:GetOverlayCount()>0
end
-- ①效果的发动检查与取对象函数：校验并选择对方场上1只符合c78610936.filter的超量怪兽作为对象，设置回额外卡组操作信息，并设定发动时禁止双方连锁任何效果。
function c78610936.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c78610936.filter(chkc) end
	-- 检查对方主要/额外怪兽区是否存在至少1只满足c78610936.filter的可取对象超量怪兽。
	if chk==0 then return Duel.IsExistingTarget(c78610936.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家显示提示信息：请选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从对方场上选择1只满足c78610936.filter的超量怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c78610936.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：预计将选中的1张对象卡返回额外卡组（CATEGORY_TOEXTRA）。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 禁止对方和自己对应这张卡的发动连锁任何魔法·陷阱·怪兽的效果。
		Duel.SetChainLimit(aux.FALSE)
	end
end
-- 墓地特召筛选函数：判断卡片当前仍在墓地且能以指定表示形式特殊召唤到对方场上（注意第30行sumpos误传POS_FACEUP，详见第10条）。
function c78610936.spfilter(c,e,tp)
	-- 【脚本缺陷/YGO311】判断卡片仍在墓地且可特殊召唤到对方场上，但此处sumpos传入了包含攻击表示的POS_FACEUP，而第49行实际仅以POS_FACEUP_DEFENSE守备表示特殊召唤；若取除的素材含连接怪兽或受禁止守备特召效果影响的怪兽，此处会误判为true并挤占对方怪兽区格子名额，导致SpecialSummonStep失败。应将POS_FACEUP改为POS_FACEUP_DEFENSE。
	return c:IsLocation(LOCATION_GRAVE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
end
-- ①效果结算函数：取除对象超量怪兽的全部素材送去墓地，将其返回额外卡组；若成功返回，则将刚才取除且仍在墓地的可特召怪兽（经王家长眠之谷过滤）尽可能往对方场上表侧守备表示特殊召唤，并令其中有等级的怪兽等级下降1星。
function c78610936.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local mg=tc:GetOverlayGroup()
	-- 将对象超量怪兽的全部超量素材以效果送去墓地（取除素材）。
	Duel.SendtoGrave(mg,REASON_EFFECT)
	-- 将对象超量怪兽返回额外卡组（SEQ_DECKTOP），仅当实际返回数量大于0时继续执行后续特召处理。
	if Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)>0 then
		-- 从刚才取除的素材组中筛选出不受王家长眠之谷影响且满足c78610936.spfilter（在墓地且可特召到对方场上）的卡片。
		local g=mg:Filter(aux.NecroValleyFilter(c78610936.spfilter),nil,e,tp)
		-- 获取对方怪兽区域的可用空格数。
		local ft=Duel.GetLocationCount(1-tp,LOCATION_MZONE)
		if ft>0 and g:GetCount()>0 then
			-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
			if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
			if g:GetCount()>ft then
				-- 当可特召怪兽数量多于对方可用空格（或受青眼精灵龙限制为1）时，提示自己选择要特殊召唤的怪兽。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				g=g:Select(tp,ft,ft,nil)
			end
			local tc=g:GetFirst()
			while tc do
				-- 将选中的怪兽以表侧守备表示特殊召唤到对方场上（分步特殊召唤）。
				Duel.SpecialSummonStep(tc,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)
				if tc:GetLevel()>0 then
					-- 这个效果特殊召唤的怪兽的等级下降1星。
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_UPDATE_LEVEL)
					e1:SetValue(-1)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
				end
				tc=g:GetNext()
			end
			-- 结束分步特殊召唤流程，统一结算特殊召唤成功及相关事件。
			Duel.SpecialSummonComplete()
		end
	end
end
