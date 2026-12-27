--宣告者の預言
-- 效果：
-- 「神光之宣告者」的降临必需。必须从手卡·自己场上把等级合计直到6的怪兽解放。这张卡的效果让「神光之宣告者」仪式召唤成功时，可以把自己墓地存在的这张卡从游戏中除外，选择为那次仪式召唤而解放的1只怪兽从自己墓地回到手卡。
function c27383110.initial_effect(c)
	-- 为这张卡添加仪式召唤效果：必须从手卡·自己场上解放等级合计恰好等于「神光之宣告者」（44665365）等级（6）的怪兽进行仪式召唤，并在仪式召唤完成时执行extraop回调。
	aux.AddRitualProcEqualCode(c,44665365,nil,nil,nil,false,c27383110.extraop)
	-- 这张卡的效果让「神光之宣告者」仪式召唤成功时，可以把自己墓地存在的这张卡从游戏中除外，选择为那次仪式召唤而解放的1只怪兽从自己墓地回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetDescription(aux.Stringid(27383110,0))  --"一只仪式解放的怪兽回到手卡"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CUSTOM+27383110)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c27383110.thcon)
	e2:SetCost(c27383110.thcost)
	e2:SetTarget(c27383110.thtg)
	e2:SetOperation(c27383110.thop)
	c:RegisterEffect(e2)
end
-- 仪式召唤成功后的额外回调：记录仪式召唤出的怪兽到效果的LabelObject，并注册一个在当前连锁串结束时（EVENT_CHAIN_END）触发自定义事件的临时连续效果。
function c27383110.extraop(e,tp,eg,ep,ev,re,r,rp,tc,mat)
	if not tc then return end
	e:SetLabelObject(tc)
	-- 这张卡的效果让「神光之宣告者」仪式召唤成功时，可以把自己墓地存在的这张卡从游戏中除外，选择为那次仪式召唤而解放的1只怪兽从自己墓地回到手卡。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_END)
	e1:SetOperation(c27383110.evop)
	e1:SetLabelObject(e)
	-- 在玩家场地上注册该临时连续效果，以便在连锁串结束时安全抛出自定义事件。
	Duel.RegisterEffect(e1,tp)
end
-- ②效果的发动条件判断函数：确认触发该自定义事件的源效果确实是这张卡自身的效果。
function c27383110.thcon(e,tp,eg,ep,ev,re,r,rp)
	return re:GetHandler()==e:GetHandler()
end
-- ②效果的代价函数：确认这张卡在墓地且可作为代价除外后，将其表侧除外。【缺陷提示】chk==0处误用IsAbleToRemove()而非IsAbleToRemoveAsCost()，详见第33行。
function c27383110.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前代价检查：确认这张卡在墓地且能被除外。【真实缺陷 YGO352】下方以REASON_COST执行Duel.Remove，但此处使用了非代价谓词IsAbleToRemove()，规范写法应改用IsAbleToRemoveAsCost()（在大宇宙、衍生物、灵摆怪兽等场景下普通判定与代价判定存在差异）。
	if chk==0 then return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsAbleToRemove() end
	-- 以代价（REASON_COST）将墓地的这张卡表侧除外。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- 回收对象过滤函数：检查卡片在自己墓地、控制者为自己、因解放送去（REASON_RELEASE）、可加入手卡且能成为本效果对象。
function c27383110.thfilter(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and c:IsReason(REASON_RELEASE)
		and c:IsAbleToHand() and c:IsCanBeEffectTarget(e)
end
-- ②效果的取对象函数：从仪式召唤出场的怪兽素材组（GetMaterial）中筛选并选择1只满足thfilter条件的怪兽作为对象。
function c27383110.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local tc=eg:GetFirst()
	local mat=tc:GetMaterial()
	if chkc then return mat:IsContains(chkc) and c27383110.thfilter(chkc,e,tp) end
	if chk==0 then return mat:IsExists(c27383110.thfilter,1,nil,e,tp) end
	-- 向自己（tp）发送选择卡片提示：“请选择要返回手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local g=mat:FilterSelect(tp,c27383110.thfilter,1,1,nil,e,tp)
	-- 将筛选出的1只解放怪兽设置为当前连锁的对象卡。
	Duel.SetTargetCard(g)
	-- 设置连锁操作信息：将选中的对象卡返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：若对象卡仍与效果关联，则将其返回持有者手卡并向对方确认。
function c27383110.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁发动时选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象怪兽返回持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家（1-tp）展示确认回到手卡的怪兽。
		Duel.ConfirmCards(1-tp,tc)
	end
end
-- 连锁串结束时的临时连续效果处理函数：抛出自定义事件EVENT_CUSTOM+27383110供墓地里的这张卡诱发回收效果，随后清理LabelObject并重置自身。
function c27383110.evop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	local tc=te:GetLabelObject()
	-- 手动触发自定义事件EVENT_CUSTOM+27383110，携带刚刚仪式召唤出的「神光之宣告者」和原仪式效果作为事件信息。
	Duel.RaiseEvent(tc,EVENT_CUSTOM+27383110,te,0,tp,tp,0)
	te:SetLabelObject(nil)
	e:Reset()
end
