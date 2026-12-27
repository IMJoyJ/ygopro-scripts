--土地ころがし
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己或者对方的场地区域1张表侧表示的卡为对象才能发动。那张卡除外。那之后，这个效果除外的卡在从被除外的玩家来看的对方的场地区域表侧表示放置。那之后，可以从被放置的玩家的墓地选原本卡名和放置的卡不同的1张场地魔法卡在被这个效果把卡除外的玩家的场地区域表侧表示放置。
function c61264008.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己或者对方的场地区域1张表侧表示的卡为对象才能发动。那张卡除外。那之后，这个效果除外的卡在从被除外的玩家来看的对方的场地区域表侧表示放置。那之后，可以从被放置的玩家的墓地选原本卡名和放置的卡不同的1张场地魔法卡在被这个效果把卡除外的玩家的场地区域表侧表示放置。（注：第37、43行MoveToField缺IsForbidden校验，详见对应行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,61264008+EFFECT_COUNT_CODE_OATH)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c61264008.target)
	e1:SetOperation(c61264008.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数filter，筛选表侧表示且可被除外的场地区域卡片
function c61264008.filter(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- 定义过滤函数filter2，筛选与指定卡名code不同的场地魔法卡（注：卡文要求「原本卡名」不同，此处用IsCode而非IsOriginalCodeRule且缺not c:IsForbidden()校验）
function c61264008.filter2(c,code)
	return c:IsType(TYPE_FIELD) and not c:IsCode(code)
end
-- 效果e1的Target回调：处理对象转移校验、发动可行性检查、选择1张场地区域卡并声明除外操作信息
function c61264008.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_FZONE) and c61264008.filter(chkc) end
	-- 发动时检查双方场地区域是否存在至少1张满足filter条件且可成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(c61264008.filter,tp,LOCATION_FZONE,LOCATION_FZONE,1,nil) end
	-- 向发动玩家显示「请选择要除外的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家从双方场地区域选择1张表侧表示且可除外的卡作为效果对象
	local g=Duel.SelectTarget(tp,c61264008.filter,tp,LOCATION_FZONE,LOCATION_FZONE,1,1,nil)
	-- 设置当前连锁对所选对象执行除外（CATEGORY_REMOVE）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 效果e1的Operation回调：除外对象卡并放置到另一方场地区域，之后可选从被放置方墓地将另一张场地魔法放置到被除外方场地区域（注：两次MoveToField均缺IsForbidden校验）
function c61264008.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的第一个对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local ttp=tc:GetControler()
		-- 若对象卡仍与效果关联，则将其以表侧表示效果除外并确认除外成功
		if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 then
			-- 获取刚刚实际被除外的卡片组g，以取出被除外的卡tc2及其原本卡名code
			local g=Duel.GetOperatedGroup()
			local tc2=g:GetFirst()
			local code=tc2:GetOriginalCode()
			-- 【缺陷 YGO382】将被除外的卡tc2表侧表示放置到对方（1-ttp）的场地区域，但缺少not tc2:IsForbidden()校验。ocgcore的Duel.MoveToField不检查STATUS_FORBIDDEN，在禁止令等声明该卡时仍会错误置入场地，违背官方裁定（fid=10758）
			if Duel.MoveToField(tc2,1-ttp,1-ttp,LOCATION_FZONE,POS_FACEUP,true)
				-- 检查被放置方（1-ttp）墓地是否存在受王家长眠之谷过滤后满足filter2条件（不同卡名场地魔法）的卡
				and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c61264008.filter2),1-ttp,LOCATION_GRAVE,0,1,nil,code)
				-- 弹窗询问发动玩家是否从墓地选1张场地魔法卡放置到场上
				and Duel.SelectYesNo(tp,aux.Stringid(61264008,0)) then  --"是否从墓地选场地魔法卡上场？"
				-- 中断效果处理，使从墓地放置场地魔法的操作与前一步不同时处理
				Duel.BreakEffect()
				-- 让发动玩家从被放置方（1-ttp）墓地选择1张受王家长眠之谷过滤后满足filter2条件的场地魔法卡
				local rg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c61264008.filter2),1-ttp,LOCATION_GRAVE,0,1,1,nil,code)
				if #rg>0 then
					-- 【缺陷 YGO382】将从墓地选出的场地魔法表侧表示放置到被除外方（ttp）的场地区域，但filter2及此处均缺少not c:IsForbidden()校验。ocgcore的Duel.MoveToField不检查STATUS_FORBIDDEN，在禁止令等适用下违背官方裁定（fid=10758）
					Duel.MoveToField(rg:GetFirst(),tp,ttp,LOCATION_FZONE,POS_FACEUP,true)
				end
			end
		end
	end
end
