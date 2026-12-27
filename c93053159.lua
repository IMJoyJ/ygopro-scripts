--白の枢機竜
-- 效果：
-- 「阿不思的落胤」＋自己墓地的卡名不同的怪兽×6
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：这张卡可以向对方怪兽全部各作1次攻击。
-- ②：这张卡的攻击宣言之际，自己必须把额外卡组1张卡送去墓地。
-- ③：1回合1次，融合召唤的这张卡在怪兽区域存在，需以「阿不思的落胤」为融合素材的融合怪兽在自己墓地有6种类以上存在的场合才能发动。双方的额外卡组的卡全部送去墓地。
local s,id,o=GetID()
-- 初始化卡片效果：登记「阿不思的落胤」卡名与素材关联、开启苏生限制，注册融合素材手续（e0）、特召限制（e1）、①全体攻击（e2）、②攻击代价（e3）及③双方额外卡组全送墓（e4）
function s.initial_effect(c)
	-- 在卡片信息中记录本卡效果文本记载了「阿不思的落胤」（68468459）的卡名
	aux.AddCodeList(c,68468459)
	-- 为本卡声明「阿不思的落胤」（68468459）为其特定融合素材卡名
	aux.AddMaterialCodeList(c,68468459)
	c:EnableReviveLimit()
	-- 「阿不思的落胤」＋自己墓地的卡名不同的怪兽×6
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_FUSION_MATERIAL)
	e0:SetCondition(s.Alba_System_Drugmata_Fusion_Condition())
	e0:SetOperation(s.Alba_System_Drugmata_Fusion_Operation())
	c:RegisterEffect(e0)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	-- ①：这张卡可以向对方怪兽全部各作1次攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"全部各作1次攻击"
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ATTACK_ALL)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ②：这张卡的攻击宣言之际，自己必须把额外卡组1张卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"额外卡组1张送墓"
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_ATTACK_COST)
	e3:SetCost(s.atcost)
	e3:SetOperation(s.atop)
	c:RegisterEffect(e3)
	-- ③：1回合1次，融合召唤的这张卡在怪兽区域存在，需以「阿不思的落胤」为融合素材的融合怪兽在自己墓地有6种类以上存在的场合才能发动。双方的额外卡组的卡全部送去墓地。（脚本缺陷YGO402：e4完全省略了SetCategory，应补充e4:SetCategory(CATEGORY_TOGRAVE)）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"双方额外全部送去墓地"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.tgcon)
	e4:SetTarget(s.tgtg)
	e4:SetOperation(s.tgop)
	c:RegisterEffect(e4)
end
-- 特殊召唤限制判定：仅允许通过融合召唤方式特殊召唤
function s.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
-- 融合素材主筛选函数：要求首张素材为「阿不思的落胤」或可代替融合素材的卡，并校验己方墓地能否凑出6只卡名不同的怪兽作为其余素材
function s.Alba_System_Drugmata_Fusion_Filter(c,mg,fc,tp,chkf,gc)
	if not c:IsFusionCode(68468459) and not c:IsHasEffect(EFFECT_FUSION_SUBSTITUTE) then return false end
	local g=mg:Filter(s.matfilter,c,tp)
	-- 临时设置全局额外组校验函数为aux.dncheck以要求卡名互不相同
	aux.GCheckAdditional=aux.dncheck
	local res=g:CheckSubGroup(s.Alba_System_Drugmata_Fusion_Gcheck,6,6,fc,tp,c,chkf,gc)
	-- 校验结束后清除全局额外组校验函数aux.GCheckAdditional
	aux.GCheckAdditional=nil
	return res
end
-- 额外6只融合素材的过滤器：要求卡片位于己方墓地且不受不可作为融合素材效果（6205579）影响
function s.matfilter(c,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and not c:IsHasEffect(6205579)
end
-- 6只墓地融合素材组合校验函数：将首张素材与6只墓地素材合并后检查调弦之魔术师限制、强制素材gc以及外部追加限制
function s.Alba_System_Drugmata_Fusion_Gcheck(g,fc,tp,ec,chkf,gc)
	local sg=g:Clone()
	sg:AddCard(ec)
	-- 检查素材组合中是否触发了调弦之魔术师的融合素材限制
	if sg:IsExists(aux.TuneMagicianCheckX,1,nil,sg,EFFECT_TUNE_MAGICIAN_F) then return false end
	if gc and not sg:IsContains(gc) then return false end
	-- 若存在外部追加融合素材校验aux.FCheckAdditional，则检查组合是否通过
	if aux.FCheckAdditional and not aux.FCheckAdditional(tp,sg,fc)
		-- 或检查外部最终目标校验aux.FGoalCheckAdditional是否通过
		or aux.FGoalCheckAdditional and not aux.FGoalCheckAdditional(tp,sg,fc) then return false end
	return g:GetClassCount(Card.GetFusionCode)==g:GetCount()
		-- 确认所选6只墓地怪兽卡名互不相同，且（不检查场地时或）额外卡组特召位置可用
		and (chkf==PLAYER_NONE or Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0)
end
-- 返回自定义融合素材条件闭包：处理g==nil的强制素材检查及常规/指定gc时的可用素材组合判定
function s.Alba_System_Drugmata_Fusion_Condition()
	return function(e,g,gc,chkf)
			-- 当g为nil时检查是否存在必须作为融合素材的效果限制（EFFECT_MUST_BE_FMATERIAL）
			if g==nil then return aux.MustMaterialCheck(nil,e:GetHandlerPlayer(),EFFECT_MUST_BE_FMATERIAL) end
			local fc=e:GetHandler()
			local tp=e:GetHandlerPlayer()
			if gc then
				if not g:IsContains(gc) then return false end
				return g:IsExists(s.Alba_System_Drugmata_Fusion_Filter,1,nil,g,fc,tp,chkf,gc)
			end
			return g:IsExists(s.Alba_System_Drugmata_Fusion_Filter,1,nil,g,fc,tp,chkf,nil)
		end
end
-- 返回自定义融合素材选择操作闭包：引导玩家依次选择首张素材与己方墓地6只卡名不同的怪兽作为融合素材
function s.Alba_System_Drugmata_Fusion_Operation()
	return function(e,tp,eg,ep,ev,re,r,rp,gc,chkf)
			local fc=e:GetHandler()
			local tp=e:GetHandlerPlayer()
			local fg=eg:Clone()
			local g=nil
			local sg=nil
			while not sg do
				if g then
					fg:AddCard(g:GetFirst())
				end
				if gc then
					if s.Alba_System_Drugmata_Fusion_Filter(gc,fg,fc,tp,chkf) then
						g=Group.FromCards(gc)
						fg:RemoveCard(gc)
						local mg=fg:Filter(s.matfilter,fc,tp)
						-- 向控制者显示提示信息“请选择要作为融合素材的卡”（强制素材gc满足首张条件时选择其余6只）
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
						sg=mg:SelectSubGroup(tp,s.Alba_System_Drugmata_Fusion_Gcheck,false,6,6,fc,tp,g:GetFirst(),chkf,gc)
					else
						-- 向控制者显示提示信息“请选择要作为融合素材的卡”（强制素材gc不满足首张条件时选择首张素材）
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
						g=fg:FilterSelect(tp,s.Alba_System_Drugmata_Fusion_Filter,1,1,nil,fg,fc,tp,chkf,gc)
						fg:Sub(g)
						local mg=fg:Filter(s.matfilter,fc,tp)
						-- 向控制者显示提示信息“请选择要作为融合素材的卡”（重新选择包含gc的其余6只墓地素材）
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
						sg=mg:SelectSubGroup(tp,s.Alba_System_Drugmata_Fusion_Gcheck,true,6,6,fc,tp,g:GetFirst(),chkf,gc)
					end
				else
					-- 向控制者显示提示信息“请选择要作为融合素材的卡”（无gc时先选择首张融合素材）
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
					g=fg:FilterSelect(tp,s.Alba_System_Drugmata_Fusion_Filter,1,1,nil,fg,fc,tp,chkf,nil)
					fg:Sub(g)
					local mg=fg:Filter(s.matfilter,fc,tp)
					-- 临时设置全局额外组校验函数为aux.dncheck以要求所选墓地怪兽卡名互不相同
					aux.GCheckAdditional=aux.dncheck
					-- 向控制者显示提示信息“请选择要作为融合素材的卡”（选择6只卡名不同的墓地怪兽）
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
					sg=mg:SelectSubGroup(tp,s.Alba_System_Drugmata_Fusion_Gcheck,true,6,6,fc,tp,g:GetFirst(),chkf)
					-- 选择完成后清除全局额外组校验函数aux.GCheckAdditional
					aux.GCheckAdditional=nil
				end
			end
			g:Merge(sg)
			-- 将最终选定的7张素材卡片组设为本次融合召唤的素材
			Duel.SetFusionMaterial(g)
		end
end
-- ②效果攻击代价过滤器：检查卡片是否可以作为代价送去墓地
function s.costfilter(c)
	return c:IsAbleToGraveAsCost()
end
-- ②效果攻击代价检查函数：确认己方额外卡组存在至少1张可作为代价送去墓地的卡
function s.atcost(e,c,tp)
	-- 检查己方额外卡组中是否存在至少1张可作为代价送去墓地的卡
	return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_EXTRA,0,1,nil)
end
-- ②效果攻击代价执行函数：从己方额外卡组选择1张卡作为代价送去墓地
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者显示提示信息“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从己方额外卡组选择1张可作为代价送去墓地的卡
	local cg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	-- 将选中的额外卡组卡片以代价原因送去墓地
	Duel.SendtoGrave(cg,REASON_COST)
end
-- ③效果发动条件过滤器：检查是否是需以「阿不思的落胤」（68468459）为融合素材的怪兽
function s.cfilter(c)
	-- 调用aux.IsMaterialListCode判断卡片c是否以「阿不思的落胤」为指定融合素材
	return aux.IsMaterialListCode(c,68468459)
end
-- ③效果发动条件函数：要求这张卡是融合召唤出场，且己方墓地有6种类以上需以「阿不思的落胤」为素材的怪兽
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方墓地中所有需以「阿不思的落胤」为融合素材的怪兽卡片组
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_GRAVE,0,nil)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
		and g:GetClassCount(Card.GetCode)>5
end
-- ③效果目标函数：确认双方额外卡组至少有1张可送去墓地的卡，并设置送去墓地的操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方额外卡组中是否存在至少1张可以送去墓地的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_EXTRA,LOCATION_EXTRA,1,nil) end
	-- 获取双方额外卡组中所有可以送去墓地的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_EXTRA,LOCATION_EXTRA,nil)
	-- 设置当前连锁的操作信息：声明将把双方额外卡组中可送墓的卡全部送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- ③效果处理函数：获取双方额外卡组可送去墓地的卡并全部以效果送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方额外卡组中所有可以送去墓地的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_EXTRA,LOCATION_EXTRA,nil)
	-- 将双方额外卡组中所有可送墓的卡以效果原因送去墓地（脚本缺陷/YGO402：e4未调用SetCategory，缺少CATEGORY_TOGRAVE，尽管tgtg中已调用SetOperationInfo声明CATEGORY_TOGRAVE，会导致依赖re:IsHasCategory(CATEGORY_TOGRAVE)的效果判定失效，应补充e4:SetCategory(CATEGORY_TOGRAVE)）
	Duel.SendtoGrave(g,REASON_EFFECT)
end
