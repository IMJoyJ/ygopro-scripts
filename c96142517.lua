--RUM－千死蛮巧
-- 效果：
-- 「升阶魔法-千死蛮巧」在1回合只能发动1张，这张卡发动的回合，自己不能用这张卡的效果以外把怪兽特殊召唤。
-- ①：以自己以及对方的墓地的相同阶级的超量怪兽各1只以上为对象才能发动。比那些怪兽阶级高1阶的1只「混沌No.」怪兽或者「混沌超量」怪兽从额外卡组特殊召唤，把作为对象的怪兽在下面重叠作为超量素材。
function c96142517.initial_effect(c)
	-- 「升阶魔法-千死蛮巧」在1回合只能发动1张，①：以自己以及对方的墓地的相同阶级的超量怪兽各1只以上为对象才能发动。比那些怪兽阶级高1阶的1只「混沌No.」怪兽或者「混沌超量」怪兽从额外卡组特殊召唤，把作为对象的怪兽在下面重叠作为超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c96142517.cost)
	e1:SetTarget(c96142517.target)
	e1:SetOperation(c96142517.activate)
	-- 【真实缺陷/YGO263】卡文明文「「升阶魔法-千死蛮巧」在1回合只能发动1张」，但注册e1前缺少 e1:SetCountLimit(1,96142517+EFFECT_COUNT_CODE_OATH)。实际影响：虽然cost限制了本回合已特召过不能发动，但当本卡发动后效果被无效（未成功特召）或发动被无效时均不会计次，玩家仍可继续发动第2张；正确做法是补上 SetCountLimit(1,96142517+EFFECT_COUNT_CODE_OATH)（发动被无效不计次，效果被无效则计次）。
	c:RegisterEffect(e1)
end
-- 发动代价：确认本回合自己还没有进行过特殊召唤；发动后注册誓约效果，本回合自己不能用这张卡的效果以外把怪兽特殊召唤。
function c96142517.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测阶段确认自己本回合的特殊召唤活动次数为0，确保发动前未进行过特殊召唤。
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c96142517.sumlimit)
	-- 向自己玩家注册该誓约限制效果，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的过滤回调：判断本次特殊召唤是否来自这张卡以外的效果，是则禁止。
function c96142517.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【真实缺陷/YGO389】直接解引用第7参数 se 调用 se:GetHandler() 缺少判空保护。ocgcore 的 field.cpp 在调用 EFFECT_CANNOT_SPECIAL_SUMMON 的 target 回调时直接传入 reason_effect，在非连锁特殊召唤或 IsPlayerCanSpecialSummon* 校验传入空效果时 se 为 nil，会触发 Lua 运行时报错 attempt to index a nil value。正确做法应改为 return not se or e:GetHandler()~=se:GetHandler()。
	return e:GetHandler()~=se:GetHandler()
end
-- 取对象候选过滤函数：筛选墓地中可作为超量素材、可成为本效果对象，且额外卡组存在比其阶级高1阶的可特殊召唤目标的超量怪兽。
function c96142517.filter1(c,e,tp)
	local rk=c:GetRank()
	return c:IsType(TYPE_XYZ) and c:IsCanOverlay() and c:IsCanBeEffectTarget(e)
		-- 检查自己额外卡组是否存在比该墓地超量怪兽阶级高1阶、且满足特殊召唤条件的「混沌No.」或「混沌超量」怪兽。
		and Duel.IsExistingMatchingCard(c96142517.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,rk+1)
end
-- 额外卡组特召目标过滤函数：筛选指定阶级的「混沌No.」或「混沌超量」怪兽，需可被本效果特殊召唤且额外卡组有可用出场格子。
function c96142517.spfilter(c,e,tp,rk)
	return c:IsRank(rk) and c:IsSetCard(0x1048,0x1073) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上是否有供该额外卡组怪兽特殊召唤出场的可用格子。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 子组追加检查函数：确保选中的所有作为对象的墓地超量怪兽阶级全部相同（阶级种类数为1）。
function c96142517.gcheck(g)
	return g:GetClassCount(Card.GetRank)==1
end
-- 子组最终校验函数：要求自己和对方墓地各至少选择1只怪兽，并特殊处理8阶怪兽对应召唤「No.C88 奇巧傀儡-灾难狮子」时的素材限制。
function c96142517.fselect(g,e,tp)
	if not g:IsExists(Card.IsControler,1,nil,tp) or not g:IsExists(Card.IsControler,1,nil,1-tp) then return false end
	-- 获取自己额外卡组中所有可特殊召唤的9阶「混沌No.」或「混沌超量」怪兽，用于8阶素材组合的可用性校验。
	local mg=Duel.GetMatchingGroup(c96142517.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp,9)
	return not g:GetFirst():IsRank(8)
		-- 若所选怪兽为8阶，则额外卡组必须有「No.C88 奇巧傀儡-灾难狮子」(6165656)以外的9阶目标，或所选素材中包含「No.88 奇巧傀儡-命运狮子」(48995978)，避免选中无法合法特召「No.C88」的组合。
		or mg:IsExists(aux.NOT(Card.IsOriginalCodeRule),1,nil,6165656) or g:IsExists(Card.IsCode,1,nil,48995978)
end
-- 结算阶段额外卡组特召过滤函数：在 spfilter 基础上再次限制若要特殊召唤「No.C88 奇巧傀儡-灾难狮子」(6165656)，对象素材中必须包含「No.88 奇巧傀儡-命运狮子」(48995978)。
function c96142517.spfilter2(c,e,tp,rk,tg)
	return c96142517.spfilter(c,e,tp,rk) and (not c:IsOriginalCodeRule(6165656) or tg:IsExists(Card.IsCode,1,nil,48995978))
end
-- 发动时的对象选择与检查函数：从双方墓地挑选相同阶级的超量怪兽各1只以上作为对象，记录其阶级并声明离开墓地和特殊召唤的操作信息。
function c96142517.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取双方墓地中所有满足 filter1 条件的候选超量怪兽组。
	local g=Duel.GetMatchingGroup(c96142517.filter1,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	if chkc then return false end
	if chk==0 then
		-- 在发动条件检查前临时设置 aux.GCheckAdditional，确保子组搜索过程中只保留阶级相同的组合。
		aux.GCheckAdditional=c96142517.gcheck
		local res=g:CheckSubGroup(c96142517.fselect,2,#g,e,tp)
		-- 发动条件检查结束后清理全局的 aux.GCheckAdditional，避免影响后续其他卡片的选卡逻辑。
		aux.GCheckAdditional=nil
		return res
	end
	-- 向自己玩家显示“请选择要作为超量素材的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 在实际选卡前临时设置 aux.GCheckAdditional，约束玩家只能选择同阶级的怪兽。
	aux.GCheckAdditional=c96142517.gcheck
	local g1=g:SelectSubGroup(tp,c96142517.fselect,false,2,#g,e,tp)
	-- 实际选卡结束后立即清除全局的 aux.GCheckAdditional。
	aux.GCheckAdditional=nil
	-- 将玩家选定的双方墓地超量怪兽组设为本次连锁的对象卡片。
	Duel.SetTargetCard(g1)
	local rk=g1:GetFirst():GetRank()
	e:SetLabel(rk)
	-- 设置离开墓地的操作信息，涉及选定的全部对象卡，用于「王家长眠之谷」等效果检测。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g1,g1:GetCount(),0,0)
	-- 设置特殊召唤的操作信息，声明将从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：筛选仍与本效果有联系的对象卡，从额外卡组选择1只比对象阶级高1阶的目标怪兽，将对象怪兽作为超量素材重叠在其下方并特殊召唤。
function c96142517.activate(e,tp,eg,ep,ev,re,r,rp)
	local rk=e:GetLabel()
	-- 从当前连锁信息中获取发动时指定的全部对象卡。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local mg=tg:Filter(Card.IsRelateToEffect,nil,e)
	if mg:GetCount()==0 then return end
	-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己额外卡组中选择1只比对象阶级高1阶且满足 spfilter2 条件的「混沌No.」或「混沌超量」怪兽。
	local g=Duel.SelectMatchingCard(tp,c96142517.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,rk+1,tg)
	local sc=g:GetFirst()
	if sc then
		local og=mg:Filter(Card.IsCanOverlay,nil)
		-- 将仍可作为超量素材的对象卡在所选额外卡组怪兽下面重叠作为超量素材。
		Duel.Overlay(sc,og)
		-- 将所选怪兽以表侧表示从额外卡组特殊召唤到自己场上。
		Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
	end
end
